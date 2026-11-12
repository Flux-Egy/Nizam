import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/habits/data/drift_habit_repository.dart';
import 'package:nizam/features/habits/domain/habit.dart';

import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftHabitRepository repository;
  final now = DateTime(2026, 1, 14, 9);
  final today = DateTime(2026, 1, 14);

  Habit habit(String id, {int sortOrder = 0}) => Habit(
    id: id,
    name: 'Habit $id',
    iconKey: 'book',
    colorValue: 0xFF00897B,
    startDay: today,
    createdAt: now,
    sortOrder: sortOrder,
  );

  setUp(() {
    db = createTestDatabase();
    repository = DriftHabitRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  test('saves and reads back every field', () async {
    await repository.save(
      Habit(
        id: 'a',
        name: 'Gym',
        iconKey: 'dumbbell',
        colorValue: 0xFFE53935,
        kind: HabitKind.good,
        frequency: HabitFrequency.specificDays,
        weekdays: {DateTime.saturday, DateTime.tuesday},
        timesPerWeek: 4,
        reminderMinutes: 18 * 60,
        startDay: today,
        createdAt: now,
        sortOrder: 2,
      ),
    );
    final loaded = (await repository.getHabits()).single;
    expect(loaded.name, 'Gym');
    expect(loaded.iconKey, 'dumbbell');
    expect(loaded.colorValue, 0xFFE53935);
    expect(loaded.frequency, HabitFrequency.specificDays);
    expect(loaded.weekdays, {DateTime.saturday, DateTime.tuesday});
    expect(loaded.timesPerWeek, 4);
    expect(loaded.reminderMinutes, 18 * 60);
    expect(loaded.startDay, today);
  });

  test('saving again updates in place and can clear the reminder', () async {
    await repository.save(habit('a').copyWith(reminderMinutes: 600));
    final loaded = (await repository.getHabits()).single;
    await repository.save(
      loaded.copyWith(name: 'Renamed', reminderMinutes: null),
    );

    final updated = (await repository.getHabits()).single;
    expect(updated.name, 'Renamed');
    expect(updated.reminderMinutes, isNull);
  });

  test('logging, unlogging and re-logging a day uses one row', () async {
    await repository.save(habit('a'));

    await repository.setLogged('a', today, true);
    expect((await repository.watchLogs().first).isLogged('a', today), isTrue);

    await repository.setLogged('a', today, false);
    expect((await repository.watchLogs().first).isLogged('a', today), isFalse);

    await repository.setLogged('a', today, true);
    expect((await repository.watchLogs().first).of('a'), {'2026-01-14'});
    expect(await db.select(db.habitLogs).get(), hasLength(1));
  });

  test('logging the same day twice is harmless', () async {
    await repository.save(habit('a'));
    await repository.setLogged('a', today, true);
    await repository.setLogged('a', today, true);
    expect((await repository.watchLogs().first).of('a'), hasLength(1));
  });

  test('logs are grouped per habit', () async {
    await repository.save(habit('a'));
    await repository.save(habit('b'));
    await repository.setLogged('a', today, true);
    await repository.setLogged('a', DateTime(2026, 1, 13), true);
    await repository.setLogged('b', today, true);

    final logs = await repository.watchLogs().first;
    expect(logs.of('a'), {'2026-01-13', '2026-01-14'});
    expect(logs.of('b'), {'2026-01-14'});
    expect(logs.of('missing'), isEmpty);
  });

  test('archived habits are hidden unless asked for', () async {
    await repository.save(habit('a'));
    await repository.save(habit('b'));
    await repository.setArchived('b', true);

    expect((await repository.getHabits()).map((h) => h.id), ['a']);
    expect(
      (await repository.getHabits(includeArchived: true)).map((h) => h.id),
      ['a', 'b'],
    );

    await repository.setArchived('b', false);
    expect(await repository.getHabits(), hasLength(2));
  });

  test('deleting a habit also removes its logs', () async {
    await repository.save(habit('a'));
    await repository.setLogged('a', today, true);
    await repository.delete('a');

    expect(await repository.getHabits(includeArchived: true), isEmpty);
    expect(await repository.watchLogs().first, isEmpty);
    // Tombstones stay behind so the deletion can be synced.
    expect((await db.select(db.habits).getSingle()).deletedAt, isNotNull);
  });

  test('habits come back in manual order', () async {
    await repository.save(habit('a', sortOrder: 1));
    await repository.save(habit('b', sortOrder: 0));
    expect((await repository.getHabits()).map((h) => h.id), ['b', 'a']);
    expect(await repository.nextSortOrder(), 2);
  });
}
