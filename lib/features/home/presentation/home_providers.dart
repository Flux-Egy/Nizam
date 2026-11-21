import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../quran/presentation/quran_providers.dart';
import '../../health/presentation/health_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../study/presentation/study_providers.dart';
import '../../tasks/presentation/task_providers.dart';
import '../data/quotes.dart';
import '../domain/daily_quote.dart';
import '../domain/life_score.dart';

/// Today's life score, recomputed whenever a task, habit or prayer changes,
/// and whenever a new prayer time begins.
final lifeScoreProvider = Provider<LifeScore>((ref) {
  final habits = ref.watch(habitOverviewsProvider).value ?? const [];
  // Only prayers whose time has come count, so the morning is not scored
  // against prayers that are still hours away.
  final prayers = (ref.watch(todayPrayersProvider) ?? const <PrayerSlot>[])
      .where((p) => p.hasStarted)
      .toList();
  // The Quran counts once a daily goal is set: pages read against it.
  final quranGoal = ref.watch(
    settingsProvider.select((s) => s.quranDailyPages),
  );
  final quranToday = quranGoal == 0
      ? 0
      : ref.watch(quranProgressProvider.select((p) => p.pagesToday));
  // Study and water count once their daily targets are set.
  final studyGoal = ref.watch(
    settingsProvider.select((s) => s.studyDailyMinutes),
  );
  final studyToday = studyGoal == 0
      ? 0
      : ref.watch(studyStatsProvider.select((s) => s.minutesToday));
  final waterGoal = ref.watch(
    settingsProvider.select((s) => s.waterTargetGlasses),
  );
  final waterToday = waterGoal == 0
      ? 0
      : ref.watch(todayLogProvider.select((l) => l.waterGlasses));
  // Active minutes (workouts and activities) once a target is set.
  final moveGoal = ref.watch(
    settingsProvider.select((s) => s.activityTargetMinutes),
  );
  final moveToday = moveGoal == 0
      ? 0
      : ref.watch(energyTodayProvider.select((e) => e.activeMinutes));
  // Steps count once a source is connected: steps against the goal.
  final stepsSource = ref.watch(settingsProvider.select((s) => s.stepSource));
  final stepsGoal = stepsSource == 0
      ? 0
      : ref.watch(settingsProvider.select((s) => s.stepGoal));
  final stepsToday = stepsGoal == 0
      ? 0
      : ref.watch(stepsStatsProvider.select((s) => s.today));
  final openToday = ref.watch(todayTasksProvider).value ?? const [];
  final doneToday = ref.watch(completedTodayProvider).value ?? const [];

  final dueHabits = habits.where((h) => h.dueToday).toList();
  return LifeScore.from(
    habitsDone: dueHabits.where((h) => h.successToday).length,
    habitsTotal: dueHabits.length,
    tasksDone: doneToday.length,
    tasksTotal: doneToday.length + openToday.length,
    prayersDone: prayers.where((p) => p.isPrayed).length,
    prayersTotal: prayers.length,
    quranDone: quranToday.clamp(0, quranGoal),
    quranTotal: quranGoal,
    studyDone: studyToday.clamp(0, studyGoal),
    studyTotal: studyGoal,
    waterDone: waterToday.clamp(0, waterGoal),
    waterTotal: waterGoal,
    moveDone: moveToday.clamp(0, moveGoal),
    moveTotal: moveGoal,
    stepsDone: stepsToday < stepsGoal ? stepsToday : stepsGoal,
    stepsTotal: stepsGoal,
  );
});

/// How many times the user tapped "another one" on the quote card today.
final quoteOffsetProvider = NotifierProvider<QuoteOffset, int>(QuoteOffset.new);

class QuoteOffset extends Notifier<int> {
  @override
  int build() {
    // Start over with the quote of the day when the date changes.
    ref.watch(todayProvider);
    return 0;
  }

  void next() => state++;
}

/// The quote currently shown on the Home screen.
final dailyQuoteProvider = Provider<DailyQuote>((ref) {
  final today = ref.watch(todayProvider);
  final offset = ref.watch(quoteOffsetProvider);
  return quoteForDay(bundledQuotes, today, offset: offset);
});
