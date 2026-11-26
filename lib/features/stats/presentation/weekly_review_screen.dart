import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/date_formatting.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../health/presentation/health_providers.dart';
import '../domain/weekly_review.dart';
import 'stats_providers.dart';

/// Mood (1 to 5) per day since 1 January of the current year.
final yearMoodProvider = StreamProvider<Map<String, int>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(healthRepositoryProvider)
      .watchDayLogs(since: DateTime(today.year))
      .map(
        (logs) => {
          for (final MapEntry(:key, :value) in logs.entries)
            if (value.mood != null) key: value.mood!,
        },
      );
});

/// This week at a glance (habits, mood, score) and the mood of the year.
class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final moods = ref.watch(yearMoodProvider).value ?? const <String, int>{};
    final review = WeeklyReview.build(
      today: today,
      scores: ref.watch(scoreHistoryProvider),
      moods: moods,
    );
    final habits = ref.watch(habitOverviewsProvider).value ?? const [];
    final weekStart = startOfWeek(today);
    final weekLogs = habits.fold<int>(
      0,
      (sum, h) => sum + h.stats.loggedThisWeek,
    );
    final best = review.bestDayIndex;
    final change = review.scoreChange;

    Widget stat(String label, String value, IconData icon) => Expanded(
      child: Column(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.weeklyReviewTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.weeklyReviewSummary,
                  icon: Icons.insights_rounded,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    stat(
                      l10n.weeklyReviewScore,
                      review.averageScore?.toString() ?? '-',
                      Icons.bolt_rounded,
                    ),
                    stat(
                      l10n.weeklyReviewHabits,
                      '$weekLogs',
                      Icons.track_changes_rounded,
                    ),
                    stat(
                      l10n.weeklyReviewMood,
                      review.averageMood?.toStringAsFixed(1) ?? '-',
                      Icons.mood_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (change != null)
                  Text(
                    change >= 0
                        ? l10n.weeklyReviewUp(change)
                        : l10n.weeklyReviewDown(-change),
                    key: const Key('review-change'),
                  ),
                if (best != null)
                  Text(
                    l10n.weeklyReviewBestDay(
                      DateFormat.EEEE(l10n.localeName).format(review.days[best]),
                      review.scores[best],
                    ),
                  ),
                Text(l10n.weeklyReviewActiveDays(review.activeDays)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Column(
                        children: [
                          Text(
                            shortWeekday(review.days[i], l10n.localeName),
                            style: theme.textTheme.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          _MoodDot(mood: review.moods[i]),
                        ],
                      ),
                  ],
                ),
                Text(
                  l10n.weeklyReviewSince(
                    DateFormat.MMMd(l10n.localeName).format(weekStart),
                  ),
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.moodYearTitle(today.year),
                  icon: Icons.grid_view_rounded,
                ),
                const SizedBox(height: 8),
                for (var m = 1; m <= 12; m++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 34,
                          child: Text(
                            DateFormat.MMM(
                              l10n.localeName,
                            ).format(DateTime(today.year, m)),
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                        for (final cell in moodMonth(today.year, m, moods))
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(0.5),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: DecoratedBox(
                                  key: cell.mood == null
                                      ? null
                                      : Key('mood-cell-${dayKey(cell.day)}'),
                                  decoration: BoxDecoration(
                                    color: _moodColor(theme, cell.mood),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        // Pad short months so every row lines up.
                        for (
                          var i = moodMonth(today.year, m, moods).length;
                          i < 31;
                          i++
                        )
                          const Expanded(child: SizedBox()),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(l10n.moodLow, style: theme.textTheme.labelSmall),
                    const SizedBox(width: 4),
                    for (var v = 1; v <= 5; v++)
                      Padding(
                        padding: const EdgeInsets.all(1),
                        child: SizedBox.square(
                          dimension: 10,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _moodColor(theme, v),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text(l10n.moodHigh, style: theme.textTheme.labelSmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Color _moodColor(ThemeData theme, int? mood) {
  final scheme = theme.colorScheme;
  if (mood == null) return scheme.surfaceContainerHighest;
  return Color.lerp(
    scheme.errorContainer,
    scheme.primary,
    ((mood - 1) / 4).clamp(0.0, 1.0),
  )!;
}

class _MoodDot extends StatelessWidget {
  const _MoodDot({required this.mood});

  final int? mood;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _moodColor(theme, mood),
        shape: BoxShape.circle,
      ),
      child: mood == null
          ? null
          : Text(
              '$mood',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
