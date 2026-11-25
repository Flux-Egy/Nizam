import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

/// [TaskRepository] backed by the local Drift (SQLite) database.
///
/// Every write stamps `updatedAt` and sets `isDirty`, and deletes are "soft"
/// (a `deletedAt` tombstone). That bookkeeping is what the background sync
/// uses to push changes to the server later.
class DriftTaskRepository implements TaskRepository {
  DriftTaskRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Timestamps are stored in UTC so they compare correctly across devices.
  DateTime _now() => _clock().toUtc();

  @override
  Stream<List<Task>> watchOpen() =>
      _query(completed: false).watch().map(_group);

  @override
  Stream<List<Task>> watchCompleted({int limit = 200}) =>
      _query(completed: true)
          .watch()
          .map((rows) => _group(rows).take(limit).toList());

  @override
  Future<List<Task>> getOpen() async =>
      _group(await _query(completed: false).get());

  @override
  Future<Task?> getById(String id) async {
    final query = _joined(
      _db.select(_db.tasks)
        ..where((t) => t.id.equals(id) & t.deletedAt.isNull()),
    );
    final tasks = _group(await query.get());
    return tasks.isEmpty ? null : tasks.first;
  }

  @override
  Future<void> save(Task task) async {
    final now = _now();
    await _db.transaction(() async {
      final row = TasksCompanion(
        id: Value(task.id),
        createdAt: Value(task.createdAt.toUtc()),
        updatedAt: Value(now),
        isDirty: const Value(true),
        title: Value(task.title),
        notes: Value(task.notes),
        dueAt: Value(task.dueAt),
        hasDueTime: Value(task.hasDueTime),
        priority: Value(task.priority),
        category: Value(task.category),
        isUrgent: Value(task.isUrgent),
        isImportant: Value(task.isImportant),
        recurrence: Value(task.recurrence),
        recurrenceWeekdays: Value(weekdaysToMask(task.recurrenceWeekdays)),
        reminderMinutesBefore: Value(task.reminderMinutesBefore),
        completedAt: Value(task.completedAt?.toUtc()),
        sortOrder: Value(task.sortOrder),
        topOnDay: Value(task.topOnDay == null ? null : dayKey(task.topOnDay!)),
        deferredOnDay: Value(
          task.deferredOnDay == null ? null : dayKey(task.deferredOnDay!),
        ),
      );
      await _db
          .into(_db.tasks)
          .insert(
            row,
            // On update keep the original creation time.
            onConflict: DoUpdate(
              (_) => row.copyWith(createdAt: const Value.absent()),
            ),
          );

      // Upsert the subtasks that are still there…
      for (final (index, subtask) in task.subtasks.indexed) {
        final subRow = SubtasksCompanion(
          id: Value(subtask.id),
          taskId: Value(task.id),
          createdAt: Value(now),
          updatedAt: Value(now),
          deletedAt: const Value(null),
          isDirty: const Value(true),
          title: Value(subtask.title),
          isDone: Value(subtask.isDone),
          sortOrder: Value(index),
        );
        await _db
            .into(_db.subtasks)
            .insert(
              subRow,
              onConflict: DoUpdate(
                (_) => subRow.copyWith(createdAt: const Value.absent()),
              ),
            );
      }

      // …and tombstone the ones the user removed.
      final keptIds = task.subtasks.map((s) => s.id).toList();
      await (_db.update(_db.subtasks)..where(
            (s) =>
                s.taskId.equals(task.id) &
                s.deletedAt.isNull() &
                s.id.isNotIn(keptIds),
          ))
          .write(_tombstoneSubtask(now));
    });
  }

  @override
  Future<void> setCompleted(String id, DateTime? completedAt) {
    return (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        completedAt: Value(completedAt?.toUtc()),
        updatedAt: Value(_now()),
        isDirty: const Value(true),
      ),
    );
  }

  @override
  Future<void> setQuadrant(String id, Quadrant quadrant) {
    return (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        isUrgent: Value(quadrant.urgent),
        isImportant: Value(quadrant.important),
        updatedAt: Value(_now()),
        isDirty: const Value(true),
      ),
    );
  }

  @override
  Future<void> softDelete(String id) async {
    final now = _now();
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
      await (_db.update(_db.subtasks)
            ..where((s) => s.taskId.equals(id) & s.deletedAt.isNull()))
          .write(_tombstoneSubtask(now));
    });
  }

  @override
  Future<void> restore(String id) async {
    final now = _now();
    await _db.transaction(() async {
      final row = await (_db.select(
        _db.tasks,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      final deletedAt = row?.deletedAt;
      if (deletedAt == null) return;

      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
      // Only bring back the subtasks that were removed together with the
      // task, not ones the user had deleted earlier on purpose.
      await (_db.update(_db.subtasks)
            ..where((s) => s.taskId.equals(id) & s.deletedAt.equals(deletedAt)))
          .write(
            SubtasksCompanion(
              deletedAt: const Value(null),
              updatedAt: Value(now),
              isDirty: const Value(true),
            ),
          );
    });
  }

  @override
  Future<void> reorder(List<String> orderedIds) async {
    if (orderedIds.length < 2) return;
    final now = _now();
    await _db.transaction(() async {
      final rows = await (_db.select(
        _db.tasks,
      )..where((t) => t.id.isIn(orderedIds))).get();

      // The reordered list may be a subset of all tasks (e.g. only today's).
      // Re-use the slots those tasks already occupy so the tasks that are not
      // on screen keep their relative positions.
      final slots = rows.map((r) => r.sortOrder).toList()..sort();
      for (var i = 1; i < slots.length; i++) {
        if (slots[i] <= slots[i - 1]) slots[i] = slots[i - 1] + 1;
      }

      final known = rows.map((r) => r.id).toSet();
      final ids = orderedIds.where(known.contains).toList();
      for (final (index, id) in ids.indexed) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
          TasksCompanion(
            sortOrder: Value(slots[index]),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
      }
    });
  }

  @override
  Future<int> deleteCompleted() {
    final now = _now();
    return (_db.update(
      _db.tasks,
    )..where((t) => t.completedAt.isNotNull() & t.deletedAt.isNull())).write(
      TasksCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }

  @override
  Future<int> nextSortOrder() async {
    final maxOrder = _db.tasks.sortOrder.max();
    final query = _db.selectOnly(_db.tasks)..addColumns([maxOrder]);
    final current = await query.map((row) => row.read(maxOrder)).getSingle();
    return (current ?? -1) + 1;
  }

  // ---------------------------------------------------------------------------

  SubtasksCompanion _tombstoneSubtask(DateTime now) => SubtasksCompanion(
    deletedAt: Value(now),
    updatedAt: Value(now),
    isDirty: const Value(true),
  );

  /// Tasks (open or completed) joined with their live subtasks.
  JoinedSelectStatement<HasResultSet, dynamic> _query({
    required bool completed,
  }) {
    final tasks = _db.select(_db.tasks)
      ..where(
        (t) =>
            t.deletedAt.isNull() &
            (completed ? t.completedAt.isNotNull() : t.completedAt.isNull()),
      );
    return _joined(tasks)..orderBy([
      if (completed)
        OrderingTerm.desc(_db.tasks.completedAt)
      else ...[
        OrderingTerm.asc(_db.tasks.sortOrder),
        OrderingTerm.asc(_db.tasks.createdAt),
      ],
      OrderingTerm.asc(_db.subtasks.sortOrder),
    ]);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined(
    SimpleSelectStatement<$TasksTable, TaskRow> tasks,
  ) {
    return tasks.join([
      leftOuterJoin(
        _db.subtasks,
        _db.subtasks.taskId.equalsExp(_db.tasks.id) &
            _db.subtasks.deletedAt.isNull(),
      ),
    ]);
  }

  /// Collapses the joined rows (one per task/subtask pair) into tasks,
  /// preserving the query's order.
  List<Task> _group(List<TypedResult> rows) {
    final taskRows = <String, TaskRow>{};
    final subtasks = <String, List<Subtask>>{};
    for (final row in rows) {
      final task = row.readTable(_db.tasks);
      taskRows.putIfAbsent(task.id, () => task);
      final sub = row.readTableOrNull(_db.subtasks);
      if (sub != null) {
        subtasks
            .putIfAbsent(task.id, () => [])
            .add(
              Subtask(
                id: sub.id,
                title: sub.title,
                isDone: sub.isDone,
                sortOrder: sub.sortOrder,
              ),
            );
      }
    }
    return [
      for (final row in taskRows.values)
        _toDomain(row, subtasks[row.id] ?? const []),
    ];
  }

  Task _toDomain(TaskRow row, List<Subtask> subtasks) => Task(
    id: row.id,
    title: row.title,
    notes: row.notes,
    dueAt: row.dueAt?.toLocal(),
    hasDueTime: row.hasDueTime,
    priority: row.priority,
    category: row.category,
    isUrgent: row.isUrgent,
    isImportant: row.isImportant,
    recurrence: row.recurrence,
    recurrenceWeekdays: weekdaysFromMask(row.recurrenceWeekdays),
    reminderMinutesBefore: row.reminderMinutesBefore,
    completedAt: row.completedAt?.toLocal(),
    sortOrder: row.sortOrder,
    topOnDay: row.topOnDay == null ? null : parseDayKey(row.topOnDay!),
    deferredOnDay: row.deferredOnDay == null
        ? null
        : parseDayKey(row.deferredOnDay!),
    createdAt: row.createdAt.toLocal(),
    subtasks: subtasks,
  );
}
