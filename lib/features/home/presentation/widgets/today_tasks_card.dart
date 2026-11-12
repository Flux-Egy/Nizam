import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../../tasks/presentation/task_editor_sheet.dart';
import '../../../tasks/presentation/task_providers.dart';
import '../../../tasks/presentation/widgets/task_tile.dart';

/// Today's tasks on the Home screen: the first few open ones, tickable in
/// place, with a shortcut to the full list.
class TodayTasksCard extends ConsumerWidget {
  const TodayTasksCard({super.key});

  /// How many tasks are listed before "and N more".
  static const int _maxShown = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 12),
      // Ticked rows disappear from the list; animate the card's height so
      // it shrinks smoothly instead of jumping.
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        alignment: Alignment.topCenter,
        curve: Curves.easeOutCubic,
        child: _content(context, ref),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final open = ref.watch(todayTasksProvider).value ?? const [];
    final doneCount = ref.watch(completedTodayProvider).value?.length ?? 0;
    final shown = open.take(_maxShown).toList();
    final hidden = open.length - shown.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: l10n.todayTasksTitle,
          icon: Icons.checklist_rounded,
          actionLabel: l10n.seeAll,
          onAction: () => context.go('/tasks'),
        ),
        if (open.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8, bottom: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    doneCount > 0
                        ? l10n.todayAllDoneMessage(doneCount)
                        : l10n.todayEmptyMessage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () =>
                      showTaskEditor(context, initialDueDay: today),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.add),
                ),
              ],
            ),
          )
        else ...[
          for (final task in shown)
            TaskTile(key: ValueKey(task.id), task: task, compact: true),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 46, top: 4),
              child: Text(
                l10n.andMore(hidden),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ],
    );
  }
}
