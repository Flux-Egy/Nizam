import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../gym/domain/workout.dart';
import '../../gym/presentation/gym_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/health_repository.dart';
import '../domain/activity.dart';
import '../domain/energy.dart';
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
    int carbsGrams = 0,
    int fatGrams = 0,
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
        carbsGrams: carbsGrams,
        fatGrams: fatGrams,
        createdAt: now,
      ),
    );
  }

  /// Logs an activity, estimating the calories from the current weight.
  Future<void> addActivity({
    required ActivityType type,
    required int minutes,
    double distanceKm = 0,
  }) {
    final now = _ref.read(clockProvider)();
    return _repo.addActivity(
      Activity(
        id: newId(),
        day: dateOnly(now),
        type: type,
        minutes: minutes,
        distanceKm: distanceKm,
        calories: Energy.burned(
          met: type.met,
          weightKg: _ref.read(currentWeightProvider),
          minutes: minutes,
        ),
        createdAt: now,
      ),
    );
  }

  Future<void> deleteActivity(String id) => _repo.deleteActivity(id);

  Future<void> logWeight(double kg) =>
      _repo.logWeight(_ref.read(todayProvider), kg);

  Future<void> deleteMeal(String id) => _repo.deleteMeal(id);
}

/// Activities of the last 30 days, newest first.
final activitiesProvider = StreamProvider<List<Activity>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(healthRepositoryProvider)
      .watchActivities(since: addDays(today, -30));
});

/// Every weigh-in, oldest first.
final weightsProvider = StreamProvider<List<WeightEntry>>(
  (ref) => ref.watch(healthRepositoryProvider).watchWeights(),
);

/// The latest weigh-in, or a typical 70 kg until there is one.
final currentWeightProvider = Provider<double>((ref) {
  final weights = ref.watch(weightsProvider).value ?? const [];
  return weights.isEmpty ? Energy.defaultWeightKg : weights.last.weightKg;
});

/// Basal metabolic rate from the profile, or null until it is filled in.
final bmrProvider = Provider<int?>((ref) {
  final s = ref.watch(settingsProvider);
  final year = ref.watch(todayProvider).year;
  return Energy.bmr(
    weightKg: ref.watch(currentWeightProvider),
    heightCm: s.heightCm,
    age: s.birthYear == 0 ? 0 : year - s.birthYear,
    sex: Sex.values[s.sexIndex.clamp(0, 2)],
  );
});

/// Today's food against what was burned.
class EnergyDay {
  const EnergyDay({
    required this.eaten,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.burnedActivities,
    required this.burnedWorkouts,
    required this.activeMinutes,
    required this.target,
  });

  final int eaten;
  final int protein;
  final int carbs;
  final int fat;
  final int burnedActivities;
  final int burnedWorkouts;
  final int activeMinutes;

  /// Calories to eat today: the user's own target, or the suggested one
  /// from the profile, plus what exercise burned. Null without either.
  final int? target;

  int get burned => burnedActivities + burnedWorkouts;
  int? get remaining => target == null ? null : target! - eaten;
}

final energyTodayProvider = Provider<EnergyDay>((ref) {
  final today = ref.watch(todayProvider);
  final settings = ref.watch(settingsProvider);
  final meals = ref.watch(todayMealsProvider);
  final activities = [
    for (final a in ref.watch(activitiesProvider).value ?? const <Activity>[])
      if (isSameDay(a.day, today)) a,
  ];
  final workouts = [
    for (final w in ref.watch(workoutsProvider).value ?? const <Workout>[])
      if (isSameDay(w.day, today)) w,
  ];
  final burnedActivities = activities.fold<int>(0, (s, a) => s + a.calories);
  final burnedWorkouts = workouts.fold<int>(0, (s, w) => s + w.calories);
  final base = settings.calorieTarget > 0
      ? settings.calorieTarget
      : Energy.suggestedTarget(
          bmr: ref.watch(bmrProvider),
          goal: WeightGoal.values[settings.weightGoalIndex.clamp(0, 2)],
        );
  return EnergyDay(
    eaten: meals.fold<int>(0, (s, m) => s + m.calories),
    protein: meals.fold<int>(0, (s, m) => s + m.proteinGrams),
    carbs: meals.fold<int>(0, (s, m) => s + m.carbsGrams),
    fat: meals.fold<int>(0, (s, m) => s + m.fatGrams),
    burnedActivities: burnedActivities,
    burnedWorkouts: burnedWorkouts,
    activeMinutes:
        activities.fold<int>(0, (s, a) => s + a.minutes) +
        workouts.fold<int>(0, (s, w) => s + w.durationMinutes),
    target: base == null ? null : base + burnedActivities + burnedWorkouts,
  );
});
