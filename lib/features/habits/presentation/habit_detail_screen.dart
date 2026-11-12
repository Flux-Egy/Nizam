import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/l10n.dart';
import '../domain/habit.dart';
import 'habit_editor_sheet.dart';
import 'habit_providers.dart';
import 'habit_visuals.dart';
import 'widgets/habit_card.dart';
import 'widgets/habit_heatmap.dart';

enum _MenuAction { archive, delete }

/// One habit in depth: streaks, completion rate and the calendar heatmap.
class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteHabitTitle),
        content: Text(l10n.deleteHabitMessage(habit.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;
    await ref.read(habitControllerProvider).delete(habit);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(habitOverviewProvider(habitId));
    final habit = value.value?.habit;

    return Scaffold(
      appBar: AppBar(
        title: Text(habit?.name ?? ''),
        actions: [
          if (habit != null) ...[
            IconButton(
              tooltip: l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showHabitEditor(context, habit: habit),
            ),
            PopupMenuButton<_MenuAction>(
              onSelected: (action) async {
                switch (action) {
                  case _MenuAction.archive:
                    final navigator = Navigator.of(context);
                    await ref
                        .read(habitControllerProvider)
                        .setArchived(habit, !habit.isArchived);
                    navigator.pop();
                  case _MenuAction.delete:
                    await _confirmDelete(context, ref, habit);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: _MenuAction.archive,
                  child: Text(habit.isArchived ? l10n.unarchive : l10n.archive),
                ),
                PopupMenuItem(
                  value: _MenuAction.delete,
                  child: Text(l10n.delete),
                ),
              ],
            ),
          ],
        ],
      ),
      body: AsyncView(
        value: value,
        data: (overview) {
          // The habit was deleted while this screen was open.
          if (overview == null) return const SizedBox.shrink();
          return _Body(overview);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body(this.overview);

  final HabitOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habit = overview.habit;
    final stats = overview.stats;
    final today = ref.watch(todayProvider);
    final color = context.colors.readable(Color(habit.colorValue));
    final percent = (stats.completionRate * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // ── Header ──────────────────────────────────────────────────────
        AppCard(
          child: Row(
            children: [
              HabitAvatar(habit: habit, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      frequencyLabel(l10n, habit),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.trackingSince(
                        DateFormat.yMMMd(l10n.localeName)
                            .format(habit.startDay),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (habit.reminderMinutes != null)
                      Text(
                        l10n.reminderAt(
                          formatMinutesOfDay(l10n, habit.reminderMinutes!),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (habit.isGood)
                HabitCheckButton(
                  done: overview.loggedToday,
                  color: color,
                  size: 52,
                  onTap: () => toggleHabitToday(ref, overview),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Numbers ─────────────────────────────────────────────────────
        Row(
          children: [
            _Stat(
              icon: Icons.local_fire_department_rounded,
              color: context.colors.streak,
              value: streakLabel(l10n, stats.currentStreak, stats.unit),
              label: habit.isGood ? l10n.currentStreak : l10n.cleanStreak,
            ),
            const SizedBox(width: 10),
            _Stat(
              icon: Icons.emoji_events_rounded,
              color: context.colors.gold,
              value: streakLabel(l10n, stats.bestStreak, stats.unit),
              label: l10n.bestStreak,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _Stat(
              icon: Icons.pie_chart_rounded,
              color: color,
              value: '$percent%',
              label: habit.isGood ? l10n.completionRate : l10n.cleanRate,
            ),
            const SizedBox(width: 10),
            _Stat(
              icon: habit.isGood
                  ? Icons.done_all_rounded
                  : Icons.report_gmailerrorred_rounded,
              color: habit.isGood ? context.colors.success : scheme.error,
              value: '${stats.totalLogged}',
              label: habit.isGood ? l10n.totalDone : l10n.totalSlips,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Calendar ────────────────────────────────────────────────────
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: l10n.history,
                icon: Icons.calendar_month_rounded,
              ),
              const SizedBox(height: 4),
              Text(
                habit.isGood ? l10n.heatmapHintGood : l10n.heatmapHintBad,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              HabitHeatmap(
                habit: habit,
                logs: overview.logs,
                today: today,
                onToggle: (day, logged) => ref
                    .read(habitControllerProvider)
                    .toggle(habit, day, logged: logged),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                value,
                key: ValueKey(value),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
