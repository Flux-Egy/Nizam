import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../gym/presentation/gym_providers.dart';
import '../../habits/domain/habit.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../health/presentation/health_providers.dart';
import '../../prayer/domain/prayer.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../study/presentation/study_providers.dart';
import '../data/score_history.dart';
import '../domain/insights.dart';

final scoreHistoryStoreProvider = Provider<ScoreHistory>(
  (ref) => ScoreHistory(ref.watch(sharedPreferencesProvider)),
);

/// Past life scores by day key.
final scoreHistoryProvider =
    NotifierProvider<ScoreHistoryNotifier, Map<String, int>>(
      ScoreHistoryNotifier.new,
    );

class ScoreHistoryNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => ref.watch(scoreHistoryStoreProvider).load();

  Future<void> record(DateTime day, int percent) async {
    if (state[dayKey(day)] == percent) return;
    state = await ref.read(scoreHistoryStoreProvider).record(dayKey(day), percent);
  }
}

/// On-time prayers in the 7 days up to [end].
int _onTimeIn(PrayerHistory history, DateTime end) {
  var count = 0;
  for (var i = 0; i < 7; i++) {
    for (final record in history.on(addDays(end, -i)).values) {
      if (record.status == PrayerStatus.onTime) count++;
    }
  }
  return count;
}

/// The coach's observations for right now.
final insightsProvider = Provider<List<Insight>>((ref) {
  final today = ref.watch(todayProvider);
  final settings = ref.watch(settingsProvider);
  final history = ref.watch(prayerHistoryProvider).value ?? const {};
  final logs = ref.watch(dayLogsProvider).value ?? const {};
  final study = ref.watch(studyStatsProvider);
  final habits = ref.watch(habitOverviewsProvider).value ?? const [];
  final week = [for (var i = 6; i >= 0; i--) addDays(today, -i)];

  return InsightEngine.analyse(
    InsightInput(
      today: today,
      now: ref.watch(clockProvider)(),
      scores: ref.watch(scoreHistoryProvider),
      prayersTracked: settings.prayerLocation != null,
      onTimeThisWeek: _onTimeIn(history, today),
      onTimeLastWeek: _onTimeIn(history, addDays(today, -7)),
      studyMinutesLast7: study.lastSevenDays,
      studyGoal: settings.studyDailyMinutes,
      studyStreak: study.streak,
      sleepHours: {
        for (final MapEntry(:key, :value) in logs.entries)
          if (value.sleepHours != null) key: value.sleepHours!,
      },
      moods: {
        for (final MapEntry(:key, :value) in logs.entries)
          if (value.mood != null) key: value.mood!,
      },
      bedtimes: [
        for (final d in week)
          if (logs[dayKey(d)]?.bedtimeMinutes != null)
            logs[dayKey(d)]!.bedtimeMinutes!,
      ],
      workoutsThisWeek: ref.watch(gymStatsProvider).workoutsThisWeek,
      waterLast7: [for (final d in week) logs[dayKey(d)]?.waterGlasses ?? 0],
      waterTarget: settings.waterTargetGlasses,
      habitsOpenToday: habits
          .where((h) => h.dueToday && h.habit.isGood && !h.loggedToday)
          .length,
      habitsMissedYesterday: habits.where((h) {
        if (!h.habit.isGood || h.loggedToday) return false;
        final yesterday = addDays(today, -1);
        return h.habit.frequency != HabitFrequency.timesPerWeek &&
            h.habit.isScheduledOn(yesterday) &&
            !h.habit.startDay.isAfter(yesterday) &&
            !h.logs.contains(dayKey(yesterday));
      }).length,
    ),
  );
});
