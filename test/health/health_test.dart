import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/health/data/health_repository.dart';
import 'package:nizam/features/health/domain/health.dart';

import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 9);
  final today = DateTime(2026, 1, 14);

  test('sleep hours cross midnight', () {
    expect(
      DayLog(day: today, bedtimeMinutes: 23 * 60, wakeMinutes: 7 * 60).sleepHours,
      8,
    );
    expect(
      DayLog(day: today, bedtimeMinutes: 60, wakeMinutes: 8 * 60).sleepHours,
      7,
    );
    expect(DayLog(day: today, wakeMinutes: 7 * 60).sleepHours, isNull);
  });

  test('copyWith can clear a rating', () {
    final log = DayLog(day: today, mood: 4);
    expect(log.copyWith(mood: () => null).mood, isNull);
    expect(log.copyWith(waterGlasses: 3).mood, 4);
  });

  group('HealthRepository', () {
    late AppDatabase db;
    late HealthRepository repo;
    setUp(() {
      db = createTestDatabase();
      repo = HealthRepository(db, clock: () => now);
    });
    tearDown(() => db.close());

    test('one check-in row per day, updated in place', () async {
      await repo.saveDayLog(DayLog(day: today, waterGlasses: 2));
      await repo.saveDayLog(DayLog(day: today, waterGlasses: 5, mood: 4));
      final logs = await repo.watchDayLogs(since: today).first;
      expect(logs['2026-01-14']!.waterGlasses, 5);
      expect(logs['2026-01-14']!.mood, 4);
      expect(await db.select(db.dayLogs).get(), hasLength(1));
    });

    test('meals are added and deleted', () async {
      await repo.addMeal(
        Meal(
          id: 'a',
          day: today,
          name: 'Koshary',
          type: MealType.lunch,
          calories: 700,
          proteinGrams: 20,
          createdAt: now,
        ),
      );
      expect((await repo.watchMeals(since: today).first).single.calories, 700);
      await repo.deleteMeal('a');
      expect(await repo.watchMeals(since: today).first, isEmpty);
    });
  });
}
