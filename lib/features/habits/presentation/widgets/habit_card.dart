import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/habit.dart';
import '../habit_providers.dart';
import '../habit_visuals.dart';

/// Ticks (or unticks) today for a habit, with a little haptic feedback.
Future<void> toggleHabitToday(WidgetRef ref, HabitOverview overview) async {
  HapticFeedback.lightImpact();
  await ref
      .read(habitControllerProvider)
      .toggle(
        overview.habit,
        ref.read(todayProvider),
        logged: overview.loggedToday,
      );
}

/// The coloured round icon of a habit.
class HabitAvatar extends StatelessWidget {
  const HabitAvatar({super.key, required this.habit, this.size = 46});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.readable(Color(habit.colorValue));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(habitIcon(habit.iconKey), color: color, size: size * 0.54),
    );
  }
}

/// The big round "done today" button of a good habit.
class HabitCheckButton extends StatelessWidget {
  const HabitCheckButton({
    super.key,
    required this.done,
    required this.color,
    required this.onTap,
    this.size = 44,
  });

  final bool done;
  final Color color;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      checked: done,
      label: l10n.habitDoneAction,
      child: InkResponse(
        onTap: onTap,
        radius: size * 0.7,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color : color.withValues(alpha: 0),
            border: Border.all(color: color, width: 2.2),
          ),
          child: AnimatedScale(
            scale: done ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: Icon(
              Icons.check_rounded,
              color: context.colors.onFill(color),
              size: size * 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

/// A habit in the habits list. Tap it to open its details.
class HabitCard extends ConsumerWidget {
  const HabitCard({super.key, required this.overview});

  final HabitOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habit = overview.habit;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      onTap: () => context.push('/habits/${habit.id}'),
      child: habit.isGood ? _GoodHabit(overview) : _BadHabit(overview),
    );
  }
}

class _GoodHabit extends ConsumerWidget {
  const _GoodHabit(this.overview);

  final HabitOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habit = overview.habit;
    final stats = overview.stats;
    final color = context.colors.readable(Color(habit.colorValue));
    final today = ref.watch(todayProvider);

    return Column(
      children: [
        Row(
          children: [
            HabitAvatar(habit: habit),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // The streak sits under the name, so on a narrow phone the
                  // name keeps the full width of the card.
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          habit.frequency == HabitFrequency.timesPerWeek
                              ? l10n.weekProgress(
                                  stats.loggedThisWeek,
                                  habit.timesPerWeek,
                                )
                              : frequencyLabel(l10n, habit),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (stats.currentStreak > 0) ...[
                        const SizedBox(width: 8),
                        _StreakBadge(
                          label: streakLabel(
                            l10n,
                            stats.currentStreak,
                            stats.unit,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            HabitCheckButton(
              done: overview.loggedToday,
              color: color,
              onTap: () => toggleHabitToday(ref, overview),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _WeekStrip(habit: habit, logs: overview.logs, today: today),
      ],
    );
  }
}

class _BadHabit extends ConsumerWidget {
  const _BadHabit(this.overview);

  final HabitOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habit = overview.habit;
    final slipped = overview.loggedToday;

    return Row(
      children: [
        HabitAvatar(habit: habit),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                habit.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                slipped
                    ? l10n.slippedToday
                    : l10n.daysClean(overview.stats.currentStreak),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: slipped ? scheme.error : context.colors.success,
                ),
              ),
            ],
          ),
        ),
        // Logging a slip is deliberately a quieter button than "done".
        slipped
            ? TextButton(
                onPressed: () => toggleHabitToday(ref, overview),
                child: Text(l10n.undo),
              )
            : OutlinedButton(
                onPressed: () => toggleHabitToday(ref, overview),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(l10n.logSlip),
              ),
      ],
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final flame = context.colors.streak;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: flame.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, size: 15, color: flame),
          const SizedBox(width: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: flame, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// The current week at a glance: seven dots, Saturday to Friday.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.habit,
    required this.logs,
    required this.today,
  });

  final Habit habit;
  final Set<String> logs;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = context.colors.readable(Color(habit.colorValue));
    final weekStart = startOfWeek(today);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 7; i++)
          Builder(
            builder: (context) {
              final day = addDays(weekStart, i);
              final done = logs.contains(dayKey(day));
              final isToday = isSameDay(day, today);
              final scheduled = habit.isScheduledOn(day);
              return Column(
                children: [
                  Text(
                    narrowWeekday(day.weekday, context.languageCode),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isToday ? color : scheme.onSurfaceVariant,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 26,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: done
                          ? color
                          : scheme.surfaceContainerHighest.withValues(
                              alpha: scheduled ? 1 : 0.4,
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}
