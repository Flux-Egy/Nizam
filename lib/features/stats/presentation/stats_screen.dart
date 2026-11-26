import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/date_formatting.dart';

import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/mini_bars.dart';
import '../../../l10n/l10n.dart';
import '../../gym/presentation/gym_providers.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../health/presentation/health_providers.dart';
import '../../prayer/domain/prayer.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../study/presentation/study_providers.dart';
import '../domain/insights.dart';
import 'stats_providers.dart';

/// The text of an insight.
String insightText(AppLocalizations l10n, Insight insight) {
  final a = insight.args;
  String weekday(int w) => DateFormat.EEEE(
    l10n.localeName,
  ).format(DateTime(2024, 1, w)); // 1 Jan 2024 was a Monday.
  String clock(int minutes) => DateFormat.jm(l10n.localeName).format(
    DateTime(2000, 1, 1, (minutes ~/ 60) % 24, minutes % 60),
  );
  return switch (insight.kind) {
    InsightKind.sleepLiftsMood => l10n.insightSleepMood(
      (a[0] / 10).toStringAsFixed(1),
      (a[1] / 10).toStringAsFixed(1),
    ),
    InsightKind.prayersUp => l10n.insightPrayersUp(a[0], a[1]),
    InsightKind.prayersDown => l10n.insightPrayersDown(a[0], a[1]),
    InsightKind.studyBelowGoal => l10n.insightStudyBelow(a[0], a[1]),
    InsightKind.studyStreak => l10n.insightStudyStreak(a[0]),
    InsightKind.bestDay => l10n.insightBestDay(weekday(a[1]), a[0]),
    InsightKind.lateBedtime => l10n.insightLateBedtime(clock(a[0])),
    InsightKind.noWorkoutYet => l10n.insightNoWorkout,
    InsightKind.lowWater => l10n.insightLowWater(a[0], a[1]),
    InsightKind.habitsAtRisk => l10n.insightHabitsAtRisk(a[0]),
    InsightKind.steadyWeek => l10n.insightSteadyWeek(a[0], a[1]),
    InsightKind.neverMissTwice => l10n.insightNeverMissTwice(a[0]),
    InsightKind.weeklyReflection => l10n.insightReflection,
  };
}

/// Weekly statistics across every module, with the coach's insights.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final week = [for (var i = 6; i >= 0; i--) addDays(today, -i)];
    final dayLabels = [
      for (final d in week) shortWeekday(d, l10n.localeName),
    ];
    final insights = ref.watch(insightsProvider);
    final scores = ref.watch(scoreHistoryProvider);
    final history = ref.watch(prayerHistoryProvider).value ?? const {};
    final hasPrayers = ref.watch(todayPrayerTimesProvider) != null;
    final study = ref.watch(studyStatsProvider);
    final logs = ref.watch(dayLogsProvider).value ?? const {};
    final gym = ref.watch(gymStatsProvider);
    final habits = ref.watch(habitOverviewsProvider).value ?? const [];

    final weekScores = [for (final d in week) scores[dayKey(d)] ?? 0];
    final scored = weekScores.where((s) => s > 0).toList();
    final onTime = [
      for (final d in week)
        history
            .on(d)
            .values
            .where((r) => r.status == PrayerStatus.onTime)
            .length,
    ];
    final sleeps = [
      for (final d in week)
        if (logs[dayKey(d)]?.sleepHours != null) logs[dayKey(d)]!.sleepHours!,
    ];
    final moods = [
      for (final d in week)
        if (logs[dayKey(d)]?.mood != null) logs[dayKey(d)]!.mood!,
    ];
    final habitRate = habits.isEmpty
        ? null
        : (habits.fold(0.0, (s, h) => s + h.stats.completionRate) /
                  habits.length *
                  100)
              .round();

    Widget section(String title, IconData icon, List<Widget> children) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: title, icon: icon),
                const SizedBox(height: 4),
                ...children,
              ],
            ),
          ),
        );

    Text caption(String text) => Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statsTitle),
        actions: [
          IconButton(
            key: const Key('open-weekly-review'),
            tooltip: l10n.weeklyReviewTitle,
            icon: const Icon(Icons.event_note_rounded),
            onPressed: () => context.push(AppRoutes.weeklyReview),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          section(l10n.insightsTitle, Icons.lightbulb_rounded, [
            if (insights.isEmpty) caption(l10n.insightsEmpty),
            for (final insight in insights)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      switch (insight.tone) {
                        InsightTone.praise => Icons.emoji_events_rounded,
                        InsightTone.warning => Icons.warning_amber_rounded,
                        InsightTone.tip => Icons.tips_and_updates_rounded,
                      },
                      size: 20,
                      color: switch (insight.tone) {
                        InsightTone.praise => context.colors.gold,
                        InsightTone.warning => scheme.error,
                        InsightTone.tip => scheme.primary,
                      },
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(insightText(l10n, insight))),
                  ],
                ),
              ),
          ]),
          section(l10n.lifeScoreTitle, Icons.speed_rounded, [
            caption(
              scored.isEmpty
                  ? l10n.statsNoScores
                  : l10n.averageScore(
                      scored.reduce((a, b) => a + b) ~/ scored.length,
                    ),
            ),
            const SizedBox(height: 10),
            MiniBars(
              values: weekScores,
              maxValue: 100,
              color: scheme.primary,
              labels: dayLabels,
            ),
          ]),
          if (hasPrayers)
            section(l10n.scorePrayers, Icons.mosque_rounded, [
              caption(
                l10n.onTimeThisWeek(onTime.fold(0, (a, b) => a + b), 35),
              ),
              const SizedBox(height: 10),
              MiniBars(
                values: onTime,
                maxValue: 5,
                color: context.colors.green,
                labels: dayLabels,
              ),
            ]),
          section(l10n.studyTitle, Icons.school_rounded, [
            caption(
              l10n.studyThisWeek(
                remainingLabel(l10n, Duration(minutes: study.minutesThisWeek)),
              ),
            ),
            const SizedBox(height: 10),
            MiniBars(
              values: study.lastSevenDays,
              color: context.colors.blue,
              labels: dayLabels,
            ),
          ]),
          section(l10n.sleepMoodTitle, Icons.bedtime_rounded, [
            caption(
              sleeps.isEmpty
                  ? l10n.statsNoSleep
                  : l10n.averageSleep(
                      (sleeps.reduce((a, b) => a + b) / sleeps.length)
                          .toStringAsFixed(1),
                    ),
            ),
            if (moods.isNotEmpty)
              caption(
                l10n.averageMood(
                  (moods.reduce((a, b) => a + b) / moods.length)
                      .toStringAsFixed(1),
                ),
              ),
          ]),
          section(l10n.gymTitle, Icons.fitness_center_rounded, [
            caption(l10n.workoutsThisWeek(gym.workoutsThisWeek)),
          ]),
          if (habitRate != null)
            section(l10n.navHabits, Icons.track_changes_rounded, [
              caption(l10n.habitsRate(habitRate)),
            ]),
        ],
      ),
    );
  }
}
