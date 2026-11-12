import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/habit.dart';
import '../domain/habit_repository.dart';

/// [HabitRepository] backed by the local Drift (SQLite) database.
class DriftHabitRepository implements HabitRepository {
  DriftHabitRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  @override
  Stream<List<Habit>> watchHabits({bool includeArchived = false}) =>
      _habitsQuery(includeArchived).watch().map(_toHabits);

  @override
  Future<List<Habit>> getHabits({bool includeArchived = false}) async =>
      _toHabits(await _habitsQuery(includeArchived).get());

  @override
  Stream<LoggedDays> watchLogs() {
    final query = _db.select(_db.habitLogs)..where((l) => l.deletedAt.isNull());
    return query.watch().map((rows) {
      final logs = <String, Set<String>>{};
      for (final row in rows) {
        logs.putIfAbsent(row.habitId, () => {}).add(row.day);
      }
      return logs;
    });
  }

  @override
  Future<void> save(Habit habit) async {
    final row = HabitsCompanion(
      id: Value(habit.id),
      createdAt: Value(habit.createdAt.toUtc()),
      updatedAt: Value(_now()),
      isDirty: const Value(true),
      name: Value(habit.name),
      iconKey: Value(habit.iconKey),
      colorValue: Value(habit.colorValue),
      kind: Value(habit.kind),
      frequency: Value(habit.frequency),
      weekdays: Value(weekdaysToMask(habit.weekdays)),
      timesPerWeek: Value(habit.timesPerWeek),
      reminderMinutes: Value(habit.reminderMinutes),
      startDay: Value(dayKey(habit.startDay)),
      isArchived: Value(habit.isArchived),
      sortOrder: Value(habit.sortOrder),
    );
    await _db
        .into(_db.habits)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  @override
  Future<void> setLogged(String habitId, DateTime day, bool logged) async {
    final now = _now();
    final key = dayKey(day);
    // Deterministic id: ticking the same day twice (or on two devices)
    // always lands on the same row.
    final id = '${habitId}_$key';

    if (logged) {
      final row = HabitLogsCompanion(
        id: Value(id),
        habitId: Value(habitId),
        day: Value(key),
        createdAt: Value(now),
        updatedAt: Value(now),
        deletedAt: const Value(null),
        isDirty: const Value(true),
      );
      await _db
          .into(_db.habitLogs)
          .insert(
            row,
            onConflict: DoUpdate(
              (_) => row.copyWith(createdAt: const Value.absent()),
            ),
          );
    } else {
      await (_db.update(_db.habitLogs)..where((l) => l.id.equals(id))).write(
        HabitLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
    }
  }

  @override
  Future<void> setArchived(String id, bool archived) {
    return (_db.update(_db.habits)..where((h) => h.id.equals(id))).write(
      HabitsCompanion(
        isArchived: Value(archived),
        updatedAt: Value(_now()),
        isDirty: const Value(true),
      ),
    );
  }

  @override
  Future<void> delete(String id) async {
    final now = _now();
    await _db.transaction(() async {
      await (_db.update(_db.habits)..where((h) => h.id.equals(id))).write(
        HabitsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
      await (_db.update(
        _db.habitLogs,
      )..where((l) => l.habitId.equals(id) & l.deletedAt.isNull())).write(
        HabitLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
    });
  }

  @override
  Future<int> nextSortOrder() async {
    final maxOrder = _db.habits.sortOrder.max();
    final query = _db.selectOnly(_db.habits)..addColumns([maxOrder]);
    final current = await query.map((row) => row.read(maxOrder)).getSingle();
    return (current ?? -1) + 1;
  }

  // ---------------------------------------------------------------------------

  SimpleSelectStatement<$HabitsTable, HabitRow> _habitsQuery(
    bool includeArchived,
  ) {
    return _db.select(_db.habits)
      ..where(
        (h) =>
            h.deletedAt.isNull() &
            (includeArchived
                ? const Constant(true)
                : h.isArchived.equals(false)),
      )
      ..orderBy([
        (h) => OrderingTerm.asc(h.sortOrder),
        (h) => OrderingTerm.asc(h.createdAt),
      ]);
  }

  List<Habit> _toHabits(List<HabitRow> rows) => [
    for (final row in rows)
      Habit(
        id: row.id,
        name: row.name,
        iconKey: row.iconKey,
        colorValue: row.colorValue,
        kind: row.kind,
        frequency: row.frequency,
        weekdays: weekdaysFromMask(row.weekdays),
        timesPerWeek: row.timesPerWeek,
        reminderMinutes: row.reminderMinutes,
        startDay: parseDayKey(row.startDay),
        isArchived: row.isArchived,
        sortOrder: row.sortOrder,
        createdAt: row.createdAt.toLocal(),
      ),
  ];
}
