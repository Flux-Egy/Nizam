import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/drift_habit_repository.dart';
import '../data/habit_reminder_scheduler.dart';
import '../domain/habit.dart';
import '../domain/habit_repository.dart';
import '../domain/habit_stats.dart';
import 'habit_controller.dart';

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => DriftHabitRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final habitReminderSchedulerProvider = Provider<HabitReminderScheduler>(
  (ref) => HabitReminderScheduler(
    ref.watch(notificationGatewayProvider),
    isEnabled: () => ref.read(settingsProvider).habitReminders,
    l10n: () => ref.read(l10nProvider),
  ),
);

/// Actions on habits (create, tick, archive…).
final habitControllerProvider = Provider<HabitController>(
  (ref) => HabitController(
    ref.watch(habitRepositoryProvider),
    ref.watch(habitReminderSchedulerProvider),
    ref.watch(clockProvider),
  ),
);

/// Live list of active (non-archived) habits.
final habitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(habitRepositoryProvider).watchHabits(),
);

/// Live list of archived habits.
final archivedHabitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref
      .watch(habitRepositoryProvider)
      .watchHabits(includeArchived: true)
      .map((habits) => habits.where((h) => h.isArchived).toList()),
);

/// Live map of every logged day, per habit.
final habitLogsProvider = StreamProvider<LoggedDays>(
  (ref) => ref.watch(habitRepositoryProvider).watchLogs(),
);

/// A habit together with its logged days and derived statistics.
class HabitOverview {
  const HabitOverview({
    required this.habit,
    required this.logs,
    required this.stats,
    required this.loggedToday,
    required this.dueToday,
  });

  final Habit habit;
  final Set<String> logs;
  final HabitStats stats;

  /// Done today (good habit) or slipped today (bad habit).
  final bool loggedToday;

  /// Whether the habit is part of today's checklist.
  final bool dueToday;

  /// Today counts as a win: done, or (for a bad habit) no slip.
  bool get successToday => habit.isGood ? loggedToday : !loggedToday;
}

/// Active habits with their stats, ready for the list and the Home screen.
final habitOverviewsProvider = Provider<AsyncValue<List<HabitOverview>>>((ref) {
  final today = ref.watch(todayProvider);
  final habits = ref.watch(habitsProvider);
  final logs = ref.watch(habitLogsProvider);
  final frozen = ref.watch(settingsProvider.select((s) => s.frozenDays));
  if (habits.hasError) {
    return AsyncValue.error(habits.error!, habits.stackTrace!);
  }
  if (logs.hasError) return AsyncValue.error(logs.error!, logs.stackTrace!);
  final habitList = habits.value;
  final logMap = logs.value;
  if (habitList == null || logMap == null) return const AsyncValue.loading();
  return AsyncValue.data([
    for (final habit in habitList)
      buildOverview(habit, logMap, today, frozenDays: frozen),
  ]);
});

/// The overview of a single habit (active or archived), or `null` once it
/// has been deleted.
final habitOverviewProvider =
    Provider.family<AsyncValue<HabitOverview?>, String>((ref, id) {
      final today = ref.watch(todayProvider);
      final active = ref.watch(habitsProvider);
      final archived = ref.watch(archivedHabitsProvider);
      final logs = ref.watch(habitLogsProvider);
      final frozen = ref.watch(settingsProvider.select((s) => s.frozenDays));
      final activeList = active.value;
      final archivedList = archived.value;
      final logMap = logs.value;
      if (activeList == null || archivedList == null || logMap == null) {
        return const AsyncValue.loading();
      }
      final habit = [
        ...activeList,
        ...archivedList,
      ].where((h) => h.id == id).firstOrNull;
      return AsyncValue.data(
        habit == null
            ? null
            : buildOverview(habit, logMap, today, frozenDays: frozen),
      );
    });

HabitOverview buildOverview(
  Habit habit,
  LoggedDays allLogs,
  DateTime today, {
  Set<String> frozenDays = const {},
}) {
  final logs = allLogs.of(habit.id);
  return HabitOverview(
    habit: habit,
    logs: logs,
    stats: HabitStatsCalculator.compute(
      habit,
      logs,
      today,
      frozenDays: frozenDays,
    ),
    loggedToday: allLogs.isLogged(habit.id, today),
    dueToday: HabitStatsCalculator.isDueOn(habit, logs, today),
  );
}
