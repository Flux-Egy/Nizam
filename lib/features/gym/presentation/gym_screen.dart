import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import 'gym_providers.dart';

/// Gym: this week's training, personal records and the workout log.
class GymScreen extends ConsumerWidget {
  const GymScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stats = ref.watch(gymStatsProvider);
    final workouts = ref.watch(workoutsProvider).value ?? const [];
    final kg = NumberFormat.decimalPattern('en');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gymTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.workout('new')),
        icon: const Icon(Icons.fitness_center_rounded),
        label: Text(l10n.newWorkout),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          AppCard(
            child: Row(
              children: [
                Icon(
                  stats.trainedToday
                      ? Icons.check_circle_rounded
                      : Icons.fitness_center_rounded,
                  color: stats.trainedToday
                      ? context.colors.success
                      : scheme.primary,
                  size: 36,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.workoutsThisWeek(stats.workoutsThisWeek),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        l10n.volumeThisWeek(
                          kg.format(stats.volumeThisWeek.round()),
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (stats.records.isNotEmpty) ...[
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: l10n.personalRecords,
                    icon: Icons.emoji_events_rounded,
                  ),
                  for (final r in stats.records.take(8))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text(r.exercise)),
                          Text(
                            l10n.setLabel(kg.format(r.weightKg), r.reps),
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: context.colors.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.history,
                  icon: Icons.history_rounded,
                ),
                if (workouts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.workoutsEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final w in workouts.take(30))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(w.name),
                    subtitle: Text(
                      '${DateFormat.MMMEd(l10n.localeName).format(w.day)}'
                      ' · ${l10n.setsCount(w.sets.length)}'
                      '${w.durationMinutes > 0 ? ' · ${l10n.minutesShort(w.durationMinutes)}' : ''}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.workout(w.id)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
