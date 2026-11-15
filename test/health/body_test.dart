import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/health/data/health_repository.dart';
import 'package:nizam/features/health/domain/activity.dart';
import 'package:nizam/features/health/domain/health.dart';

import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 9);
  final today = DateTime(2026, 1, 14);
  late AppDatabase db;
  late HealthRepository repo;
  setUp(() {
    db = createTestDatabase();
    repo = HealthRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  test('activities are logged and deleted', () async {
    await repo.addActivity(
      Activity(
        id: 'a',
        day: today,
        type: ActivityType.running,
        minutes: 30,
        distanceKm: 5,
        calories: 343,
        createdAt: now,
      ),
    );
    final list = await repo.watchActivities(since: today).first;
    expect(list.single.type, ActivityType.running);
    expect(list.single.distanceKm, 5);
    await repo.deleteActivity('a');
    expect(await repo.watchActivities(since: today).first, isEmpty);
  });

  test('one weigh-in per day, oldest first', () async {
    await repo.logWeight(DateTime(2026, 1, 1), 72);
    await repo.logWeight(today, 71.5);
    await repo.logWeight(today, 71.2);
    final weights = await repo.watchWeights().first;
    expect(weights.map((w) => w.weightKg), [72, 71.2]);
  });

  test('meals keep carbs and fat', () async {
    await repo.addMeal(
      Meal(
        id: 'm',
        day: today,
        name: 'Koshary',
        type: MealType.lunch,
        calories: 700,
        proteinGrams: 20,
        carbsGrams: 125,
        fatGrams: 12,
        createdAt: now,
      ),
    );
    final meal = (await repo.watchMeals(since: today).first).single;
    expect((meal.carbsGrams, meal.fatGrams), (125, 12));
  });
}
