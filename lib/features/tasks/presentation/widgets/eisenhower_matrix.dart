import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/async_view.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/task.dart';
import '../../domain/task_filters.dart';
import '../task_editor_sheet.dart';
import '../task_labels.dart';
import '../task_providers.dart';
import 'task_tile.dart';

/// The urgent/important 2×2 grid. Long-press a task and drag it onto another
/// quadrant to re-prioritise it.
class EisenhowerMatrix extends ConsumerWidget {
  const EisenhowerMatrix({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncView(
      value: ref.watch(openTasksProvider),
      data: (open) => Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                context.l10n.matrixDragHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _QuadrantCard(Quadrant.doNow, open),
                  const SizedBox(width: 10),
                  _QuadrantCard(Quadrant.schedule, open),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _QuadrantCard(Quadrant.quick, open),
                  const SizedBox(width: 10),
                  _QuadrantCard(Quadrant.later, open),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuadrantCard extends ConsumerWidget {
  const _QuadrantCard(this.quadrant, this.open);

  final Quadrant quadrant;
  final List<Task> open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tasks = TaskFilters.inQuadrant(open, quadrant);
    final color = quadrant.color(context);

    return Expanded(
      child: DragTarget<Task>(
        onWillAcceptWithDetails: (details) => details.data.quadrant != quadrant,
        onAcceptWithDetails: (details) => ref
            .read(taskControllerProvider)
            .moveToQuadrant(details.data, quadrant),
        builder: (context, candidates, _) {
          final hovering = candidates.isNotEmpty;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: color.withValues(alpha: hovering ? 0.22 : 0.09),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color.withValues(alpha: hovering ? 0.9 : 0.3),
                width: hovering ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              quadrant.title(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                            Text(
                              quadrant.hint(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: color.withValues(alpha: 0.2),
                        child: Text(
                          '${tasks.length}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: tasks.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.inbox_rounded,
                            color: color.withValues(alpha: 0.35),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 8),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) =>
                              _MatrixTask(tasks[index]),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MatrixTask extends ConsumerWidget {
  const _MatrixTask(this.task);

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final row = Row(
      children: [
        TaskCheckbox(
          task: task,
          size: 20,
          onTap: () => toggleTaskCompletion(context, ref, task),
        ),
        Expanded(
          child: Text(
            task.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );

    return LongPressDraggable<Task>(
      data: task,
      // What follows the finger while dragging.
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        color: theme.colorScheme.surfaceContainerHigh,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: row),
      child: InkWell(
        onTap: () => showTaskEditor(context, task: task),
        child: row,
      ),
    );
  }
}
