import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../domain/day_planner.dart';
import 'planner_providers.dart';

/// The Smart Planner: today's timeline, built around the prayers.
class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final plan = ref.watch(dayPlanProvider);
    final format = DateFormat.jm(l10n.localeName);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.plannerTitle)),
      body: plan.items.isEmpty && plan.unscheduled.isEmpty
          ? EmptyState(
              icon: Icons.view_timeline_rounded,
              title: l10n.plannerEmptyTitle,
              message: l10n.plannerEmptyMessage,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  l10n.plannerSummary(
                    remainingLabel(
                      l10n,
                      Duration(minutes: plan.plannedMinutes),
                    ),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      for (final item in plan.items)
                        _PlanRow(item: item, format: format),
                    ],
                  ),
                ),
                if (plan.unscheduled.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeader(
                          title: l10n.plannerNoRoom,
                          icon: Icons.schedule_rounded,
                        ),
                        Text(
                          l10n.plannerNoRoomHint,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        for (final item in plan.unscheduled)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text('• ${item.title}'),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.item, required this.format});

  final PlanItem item;
  final DateFormat format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (item.kind == PlanKind.rest) {
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(92, 0, 16, 0),
        child: Row(
          children: [
            Icon(Icons.coffee_rounded, size: 14, color: scheme.outline),
            const SizedBox(width: 6),
            Text(
              l10n.planRest(item.duration.inMinutes),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.outline,
              ),
            ),
          ],
        ),
      );
    }

    final (IconData icon, Color color) = switch (item.kind) {
      PlanKind.prayer => (Icons.mosque_rounded, context.colors.green),
      PlanKind.fixedTask => (Icons.event_rounded, context.colors.orange),
      PlanKind.task => (Icons.check_circle_outline_rounded, scheme.primary),
      PlanKind.study => (Icons.school_rounded, context.colors.blue),
      PlanKind.quran => (Icons.menu_book_rounded, context.colors.purple),
      PlanKind.rest => (Icons.coffee_rounded, scheme.outline),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              format.format(item.start),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            width: 4,
            height: 40,
            margin: const EdgeInsetsDirectional.only(end: 10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: item.isFixed ? FontWeight.w700 : null,
                  ),
                ),
                Text(
                  '${format.format(item.start)} – ${format.format(item.end)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
