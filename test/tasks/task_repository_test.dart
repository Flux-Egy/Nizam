import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/tasks/data/drift_task_repository.dart';
import 'package:nizam/features/tasks/domain/task.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftTaskRepository repository;
  var now = DateTime(2026, 1, 10, 9);

  Task task(
    String id, {
    int sortOrder = 0,
    List<Subtask> subtasks = const [],
  }) => Task(
    id: id,
    title: 'Task $id',
    createdAt: now,
    sortOrder: sortOrder,
    subtasks: subtasks,
  );

  setUp(() {
    now = DateTime(2026, 1, 10, 9);
    db = createTestDatabase();
    repository = DriftTaskRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  test('saves and reads back every field', () async {
    final original = Task(
      id: 'a',
      title: 'Revise physics',
      notes: 'Chapter 3',
      dueAt: DateTime(2026, 1, 12, 17, 30),
      hasDueTime: true,
      priority: TaskPriority.high,
      category: TaskCategory.study,
      isUrgent: true,
      isImportant: true,
      recurrence: RecurrenceType.weekdays,
      recurrenceWeekdays: {DateTime.saturday, DateTime.monday},
      reminderMinutesBefore: 30,
      createdAt: now,
      sortOrder: 4,
      subtasks: const [
        Subtask(id: 's1', title: 'Read'),
        Subtask(id: 's2', title: 'Solve', isDone: true),
      ],
    );
    await repository.save(original);

    final loaded = (await repository.getById('a'))!;
    expect(loaded.title, 'Revise physics');
    expect(loaded.notes, 'Chapter 3');
    expect(loaded.dueAt, DateTime(2026, 1, 12, 17, 30));
    expect(loaded.dueAt!.isUtc, isFalse);
    expect(loaded.hasDueTime, isTrue);
    expect(loaded.priority, TaskPriority.high);
    expect(loaded.category, TaskCategory.study);
    expect(loaded.quadrant, Quadrant.doNow);
    expect(loaded.recurrence, RecurrenceType.weekdays);
    expect(loaded.recurrenceWeekdays, {DateTime.saturday, DateTime.monday});
    expect(loaded.reminderMinutesBefore, 30);
    expect(loaded.sortOrder, 4);
    expect(loaded.subtasks.map((s) => s.title), ['Read', 'Solve']);
    expect(loaded.subtasks.map((s) => s.isDone), [false, true]);
  });

  test('saving again updates the task and removes dropped subtasks', () async {
    await repository.save(
      task(
        'a',
        subtasks: const [
          Subtask(id: 's1', title: 'One'),
          Subtask(id: 's2', title: 'Two'),
        ],
      ),
    );
    final loaded = (await repository.getById('a'))!;
    await repository.save(
      loaded.copyWith(title: 'Renamed', subtasks: [loaded.subtasks.last]),
    );

    final updated = (await repository.getById('a'))!;
    expect(updated.title, 'Renamed');
    expect(updated.subtasks.map((s) => s.id), ['s2']);
    expect(await repository.getOpen(), hasLength(1));
  });

  test('completing moves a task from open to completed and back', () async {
    await repository.save(task('a'));
    await repository.setCompleted('a', now);

    expect(await repository.getOpen(), isEmpty);
    final completed = await repository.watchCompleted().first;
    expect(completed.single.id, 'a');
    expect(completed.single.completedAt, now);

    await repository.setCompleted('a', null);
    expect((await repository.getOpen()).single.isCompleted, isFalse);
  });

  test('soft delete hides a task and restore brings it back', () async {
    await repository.save(
      task(
        'a',
        subtasks: const [Subtask(id: 's1', title: 'One')],
      ),
    );
    await repository.softDelete('a');
    expect(await repository.getOpen(), isEmpty);
    expect(await repository.getById('a'), isNull);

    // The row is kept as a tombstone for sync, not physically removed.
    final row = await (db.select(db.tasks)).getSingle();
    expect(row.deletedAt, isNotNull);
    expect(row.isDirty, isTrue);

    await repository.restore('a');
    final restored = (await repository.getById('a'))!;
    expect(restored.subtasks.single.title, 'One');
  });

  test('restore does not resurrect subtasks removed earlier', () async {
    await repository.save(
      task(
        'a',
        subtasks: const [
          Subtask(id: 's1', title: 'Keep'),
          Subtask(id: 's2', title: 'Removed earlier'),
        ],
      ),
    );
    final loaded = (await repository.getById('a'))!;
    await repository.save(loaded.copyWith(subtasks: [loaded.subtasks.first]));

    now = now.add(const Duration(minutes: 5));
    await repository.softDelete('a');
    await repository.restore('a');

    final restored = (await repository.getById('a'))!;
    expect(restored.subtasks.map((s) => s.title), ['Keep']);
  });

  test('open tasks come back in manual order', () async {
    await repository.save(task('a', sortOrder: 2));
    await repository.save(task('b', sortOrder: 0));
    await repository.save(task('c', sortOrder: 1));
    expect((await repository.getOpen()).map((t) => t.id), ['b', 'c', 'a']);
    expect(await repository.nextSortOrder(), 3);
  });

  test('reordering a subset keeps other tasks in place', () async {
    for (final (index, id) in ['a', 'b', 'c', 'd'].indexed) {
      await repository.save(task(id, sortOrder: index));
    }
    // Only a, c and d are on screen; move d to the top of those.
    await repository.reorder(['d', 'a', 'c']);
    expect((await repository.getOpen()).map((t) => t.id), ['d', 'b', 'a', 'c']);
  });

  test('reordering works when sort orders collide', () async {
    await repository.save(task('a'));
    await repository.save(task('b'));
    await repository.save(task('c'));
    await repository.reorder(['c', 'a', 'b']);
    expect((await repository.getOpen()).map((t) => t.id), ['c', 'a', 'b']);
  });

  test('setQuadrant updates both Eisenhower flags', () async {
    await repository.save(task('a'));
    await repository.setQuadrant('a', Quadrant.schedule);
    final loaded = (await repository.getById('a'))!;
    expect(loaded.isImportant, isTrue);
    expect(loaded.isUrgent, isFalse);
  });

  test('deleteCompleted only removes completed tasks', () async {
    await repository.save(task('a'));
    await repository.save(task('b'));
    await repository.setCompleted('a', now);

    expect(await repository.deleteCompleted(), 1);
    expect(await repository.watchCompleted().first, isEmpty);
    expect((await repository.getOpen()).single.id, 'b');
  });

  test('watchOpen emits again when a subtask changes', () async {
    await repository.save(
      task(
        'a',
        subtasks: const [Subtask(id: 's1', title: 'One')],
      ),
    );
    final emissions = <List<Task>>[];
    final subscription = repository.watchOpen().listen(emissions.add);
    await pumpEventQueue();

    final loaded = (await repository.getById('a'))!;
    await repository.save(
      loaded.copyWith(subtasks: [loaded.subtasks.first.copyWith(isDone: true)]),
    );
    await pumpEventQueue();
    await subscription.cancel();

    expect(emissions.last.single.doneSubtasks, 1);
  });
}
