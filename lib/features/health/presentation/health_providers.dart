import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../data/health_repository.dart';
import '../domain/health.dart';

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Check-ins for the last 30 days, by day key.
final dayLogsProvider = StreamProvider<Map<String, DayLog>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(healthRepositoryProvider)
      .watchDayLogs(since: addDays(today, -30));
});

/// Today's check-in (empty until something is logged).
final todayLogProvider = Provider<DayLog>((ref) {
  final today = ref.watch(todayProvider);
  final logs = ref.watch(dayLogsProvider).value ?? const {};
  return logs[dayKey(today)] ?? DayLog(day: today);
});

/// Meals of the last 7 days.
final mealsProvider = StreamProvider<List<Meal>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(healthRepositoryProvider)
      .watchMeals(since: addDays(today, -7));
});

final todayMealsProvider = Provider<List<Meal>>((ref) {
  final today = ref.watch(todayProvider);
  return [
    for (final m in ref.watch(mealsProvider).value ?? const <Meal>[])
      if (isSameDay(m.day, today)) m,
  ];
});

/// Writes to the check-ins and meals.
final healthActionsProvider = Provider<HealthActions>(HealthActions.new);

class HealthActions {
  HealthActions(this._ref);

  final Ref _ref;

  HealthRepository get _repo => _ref.read(healthRepositoryProvider);

  /// Applies [change] to today's check-in and saves it.
  Future<void> updateToday(DayLog Function(DayLog) change) =>
      _repo.saveDayLog(change(_ref.read(todayLogProvider)));

  Future<void> addWater(int glasses) => updateToday(
    (log) => log.copyWith(
      waterGlasses: (log.waterGlasses + glasses).clamp(0, 40),
    ),
  );

  Future<void> addMeal({
    required String name,
    required MealType type,
    int calories = 0,
    int proteinGrams = 0,
  }) {
    final now = _ref.read(clockProvider)();
    return _repo.addMeal(
      Meal(
        id: newId(),
        day: dateOnly(now),
        name: name,
        type: type,
        calories: calories,
        proteinGrams: proteinGrams,
        createdAt: now,
      ),
    );
  }

  Future<void> deleteMeal(String id) => _repo.deleteMeal(id);
}
