import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../../habits/presentation/habit_providers.dart';
import '../../../habits/presentation/habit_visuals.dart';
import '../../../habits/presentation/widgets/habit_card.dart';

/// Today's habit checklist on the Home screen.
class TodayHabitsCard extends ConsumerWidget {
  const TodayHabitsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = ref.watch(habitOverviewsProvider).value ?? const [];
    final due = all.where((o) => o.dueToday).toList();

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.todayHabitsTitle,
            icon: Icons.track_changes_rounded,
            actionLabel: l10n.seeAll,
            onAction: () => context.go('/habits'),
          ),
          if (due.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8, bottom: 4),
              child: Text(
                all.isEmpty ? l10n.habitsEmptyMessage : l10n.noHabitsToday,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final overview in due)
            _HabitRow(key: ValueKey(overview.habit.id), overview: overview),
        ],
      ),
    );
  }
}

class _HabitRow extends ConsumerWidget {
  const _HabitRow({super.key, required this.overview});

  final HabitOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habit = overview.habit;
    final stats = overview.stats;
    final color = context.colors.readable(Color(habit.colorValue));

    final String subtitle;
    final Color subtitleColor;
    if (habit.isBad) {
      subtitle = overview.loggedToday
          ? l10n.slippedToday
          : l10n.daysClean(stats.currentStreak);
      subtitleColor = overview.loggedToday
          ? scheme.error
          : context.colors.success;
    } else {
      subtitle = stats.currentStreak > 0
          ? l10n.streakOf(streakLabel(l10n, stats.currentStreak, stats.unit))
          : frequencyLabel(l10n, habit);
      subtitleColor = scheme.onSurfaceVariant;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => context.push('/habits/${habit.id}'),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 6, bottom: 6, end: 8),
        child: Row(
          children: [
            HabitAvatar(habit: habit, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            if (habit.isGood)
              HabitCheckButton(
                done: overview.loggedToday,
                color: color,
                size: 36,
                onTap: () => toggleHabitToday(ref, overview),
              )
            else
              Icon(
                overview.loggedToday
                    ? Icons.sentiment_dissatisfied_rounded
                    : Icons.shield_rounded,
                color: subtitleColor,
              ),
          ],
        ),
      ),
    );
  }
}
