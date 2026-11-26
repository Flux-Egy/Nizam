import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/health_platform.dart';
import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/time/streaks.dart';
import '../../../core/utils/ids.dart';
import '../../../l10n/l10n.dart';
import '../../gym/domain/workout.dart';
import '../../gym/presentation/gym_providers.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../data/health_reminder_scheduler.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/health_repository.dart';
import '../data/health_sync.dart';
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

  Future<void> addWater(int glasses) async {
    DayLog? updated;
    await updateToday((log) {
      updated = log.copyWith(
        waterGlasses: (log.waterGlasses + glasses).clamp(0, 40),
      );
      return updated!;
    });
    // The water nudges are smart: they rebuild (and stop at the target)
    // every time the intake changes.
    await _ref
        .read(healthReminderControllerProvider)
        .resync(waterOnly: true, todayLog: updated);
  }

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

  Future<void> logMeasurement(Measurement measurement) =>
      _repo.logMeasurement(measurement);

  Future<void> deleteMeasurement(DateTime day) => _repo.deleteMeasurement(day);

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

/// Every body-measurement entry, oldest first.
final measurementsProvider = StreamProvider<List<Measurement>>(
  (ref) => ref.watch(healthRepositoryProvider).watchMeasurements(),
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

// ── Steps and smartwatch data ──────────────────────────────────────────────

final healthSyncProvider = Provider<HealthSync>(
  (ref) => HealthSync(
    platform: ref.watch(healthPlatformProvider),
    repository: ref.watch(healthRepositoryProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Steps, distance, calories and heart rate for the last 30 days.
final healthDaysProvider = StreamProvider<Map<String, HealthDay>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(healthRepositoryProvider)
      .watchHealthDays(since: addDays(today, -30));
});

/// Today's steps and watch data (empty until synced).
final todayHealthProvider = Provider<HealthDay>((ref) {
  final today = ref.watch(todayProvider);
  final days = ref.watch(healthDaysProvider).value ?? const {};
  return days[dayKey(today)] ?? HealthDay(day: today);
});

/// Steps against the goal: today, the last 7 days and the streak of days
/// that reached it.
class StepsStats {
  const StepsStats({
    required this.today,
    required this.goal,
    required this.lastSevenDays,
    required this.streak,
    required this.weekAverage,
  });

  final int today;
  final int goal;
  final List<int> lastSevenDays;
  final Streak streak;
  final int weekAverage;
}

final stepsStatsProvider = Provider<StepsStats>((ref) {
  final today = ref.watch(todayProvider);
  final goal = ref.watch(settingsProvider.select((s) => s.stepGoal));
  final days = ref.watch(healthDaysProvider).value ?? const {};
  final week = [
    for (var i = 6; i >= 0; i--) days[dayKey(addDays(today, -i))]?.steps ?? 0,
  ];
  return StepsStats(
    today: week.last,
    goal: goal,
    lastSevenDays: week,
    streak: dailyStreak([
      for (final MapEntry(:key, :value) in days.entries)
        if (goal > 0 && value.steps >= goal) key,
    ], today),
    weekAverage: week.reduce((a, b) => a + b) ~/ week.length,
  );
});

/// Connecting a step source and syncing it.
final stepSourceActionsProvider = Provider<StepSourceActions>(
  StepSourceActions.new,
);

/// Why connecting did not work, for the message shown.
enum ConnectProblem { none, notInstalled, updateRequired, denied }

class StepSourceActions {
  StepSourceActions(this._ref);

  final Ref _ref;

  /// Asks for Health Connect access (steps, distance, calories, heart rate,
  /// sleep, weight) and switches steps to it if steps were granted.
  Future<ConnectProblem> connectHealthConnect() async {
    final platform = _ref.read(healthPlatformProvider);
    switch (await platform.status()) {
      case HealthConnectStatus.unavailable:
        return ConnectProblem.notInstalled;
      case HealthConnectStatus.updateRequired:
        return ConnectProblem.updateRequired;
      case HealthConnectStatus.available:
        break;
    }
    var granted = await platform.grantedPermissions();
    if (!granted.contains('steps')) {
      granted = await platform.requestPermissions();
    }
    if (!granted.contains('steps')) return ConnectProblem.denied;
    await _ref
        .read(settingsProvider.notifier)
        .change((s) => s.copyWith(stepSource: StepSource.healthConnect));
    await syncNow();
    return ConnectProblem.none;
  }

  /// Uses the phone's step sensor instead.
  Future<ConnectProblem> useSensor() async {
    final platform = _ref.read(healthPlatformProvider);
    if (!await platform.sensorAvailable()) return ConnectProblem.notInstalled;
    if (!await platform.requestActivityRecognition()) {
      return ConnectProblem.denied;
    }
    await _ref
        .read(settingsProvider.notifier)
        .change((s) => s.copyWith(stepSource: StepSource.sensor));
    await syncNow();
    return ConnectProblem.none;
  }

  Future<void> disconnect() => _ref
      .read(settingsProvider.notifier)
      .change((s) => s.copyWith(stepSource: StepSource.none));

  Future<HealthSyncResult> syncNow() async {
    final source = _ref.read(settingsProvider).stepSource;
    if (source == StepSource.none) return const HealthSyncResult(ok: false);
    return _ref.read(healthSyncProvider).sync(source);
  }

  Future<void> openHealthConnect() =>
      _ref.read(healthPlatformProvider).openHealthConnect();
}

final healthReminderSchedulerProvider = Provider<HealthReminderScheduler>(
  (ref) => HealthReminderScheduler(
    ref.watch(notificationGatewayProvider),
    l10n: () => ref.read(l10nProvider),
  ),
);

final healthReminderControllerProvider = Provider<HealthReminderController>(
  HealthReminderController.new,
);

/// Rebuilds the water and Fajr-bedtime reminders from the latest state.
/// Widgets and the app shell reach this through the provider, so it works
/// with a plain [Ref] rather than needing a widget.
class HealthReminderController {
  HealthReminderController(this._ref);

  final Ref _ref;

  Future<void> resync({bool waterOnly = false, DayLog? todayLog}) async {
    final scheduler = _ref.read(healthReminderSchedulerProvider);
    final settings = _ref.read(settingsProvider);
    final now = _ref.read(clockProvider)();
    await scheduler.resyncWater(
      settings,
      todayLog ?? _ref.read(todayLogProvider),
      now,
    );
    if (!waterOnly) {
      await scheduler.resyncWindDown(settings);
      await scheduler.resyncBedtime(
        settings,
        _ref.read(prayerTimesProvider(addDays(_ref.read(todayProvider), 1))),
        now,
      );
    }
  }
}
