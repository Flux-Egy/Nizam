import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/gym_plan.dart';
import 'gym_providers.dart';

final gymPlanProvider = Provider<GymPlan>((ref) {
  final workouts = ref.watch(workoutsProvider).value ?? const [];
  return GymPlan.from(workouts, ref.watch(todayProvider));
});

/// The adaptive weekly plan: suggested training days from recent momentum.
class GymPlanCard extends ConsumerWidget {
  const GymPlanCard({super.key});

  String _kindLabel(AppLocalizations l10n, GymPlanKind kind) => switch (kind) {
    GymPlanKind.fullBody => l10n.gymPlanFullBody,
    GymPlanKind.push => l10n.gymPlanPush,
    GymPlanKind.pull => l10n.gymPlanPull,
    GymPlanKind.legs => l10n.gymPlanLegs,
    GymPlanKind.upper => l10n.gymPlanUpper,
    GymPlanKind.lower => l10n.gymPlanLower,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plan = ref.watch(gymPlanProvider);
    final today = ref.watch(todayProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.map_outlined, color: context.colors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.gymPlanTitle,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Flexible(
                child: Text(
                  l10n.gymPlanFromLastWeek(plan.lastWeekTrained),
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (plan.days.isEmpty)
            Text(
              l10n.gymPlanDone,
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final day in plan.days)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: day.weekday == today.weekday
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${DateFormat.E(l10n.localeName).format(
                        // 1 Jan 2024 was a Monday, so +weekday lands right.
                        DateTime(2024, 1, day.weekday),
                      )} · ${_kindLabel(l10n, day.kind)}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: day.weekday == today.weekday
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: day.weekday == today.weekday
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
