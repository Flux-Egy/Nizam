import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/task.dart';
import '../task_editor_sheet.dart';
import '../task_labels.dart';
import '../task_providers.dart';

/// Completes [task] (or re-opens it) and shows a snackbar with an undo.
Future<void> toggleTaskCompletion(
  BuildContext context,
  WidgetRef ref,
  Task task,
) async {
  final controller = ref.read(taskControllerProvider);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  HapticFeedback.lightImpact();

  if (task.isCompleted) {
    await controller.reopen(task);
    return;
  }
  final spawnedId = await controller.complete(task);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.taskCompletedMessage),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => controller.undoComplete(task, spawnedId),
        ),
      ),
    );
}

/// Deletes [task] and shows a snackbar with an undo.
Future<void> deleteTaskWithUndo(
  BuildContext context,
  WidgetRef ref,
  Task task,
) async {
  final controller = ref.read(taskControllerProvider);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;

  await controller.delete(task);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.taskDeletedMessage),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => controller.restore(task),
        ),
      ),
    );
}

/// The round, priority-coloured checkbox of a task.
class TaskCheckbox extends StatelessWidget {
  const TaskCheckbox({
    super.key,
    required this.task,
    required this.onTap,
    this.size = 26,
  });

  final Task task;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = task.priority.color(context);
    final done = task.isCompleted;
    return Semantics(
      checked: done,
      button: true,
      label: context.l10n.taskDoneAction,
      child: InkResponse(
        onTap: onTap,
        radius: size,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? color : color.withValues(alpha: 0.12),
              border: Border.all(color: color, width: 2),
            ),
            child: done
                ? Icon(
                    Icons.check_rounded,
                    size: size * 0.65,
                    color: context.colors.onFill(color),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// One task row: checkbox, title and a line of small details.
class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task, this.compact = false});

  final Task task;

  /// Compact tiles (Home card, matrix) hide the details line.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final now = ref.watch(clockProvider)();
    final done = task.isCompleted;
    final overdue = task.isOverdue(now);

    return InkWell(
      onTap: () => showTaskEditor(context, task: task),
      onLongPress: () => _showDayMenu(context, ref),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: compact ? 0 : 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TaskCheckbox(
              task: task,
              onTap: () => toggleTaskCompletion(context, ref, task),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: done ? scheme.onSurfaceVariant : scheme.onSurface,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                    child: Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!compact || task.dueAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (isTopOn(task, today))
                            _Detail(
                              icon: Icons.star_rounded,
                              label: l10n.taskTopMarker,
                              color: scheme.primary,
                            ),
                          if (task.dueAt != null)
                            _Detail(
                              icon: Icons.event_rounded,
                              label: formatDue(l10n, task, today),
                              color: overdue ? scheme.error : null,
                            ),
                          if (!compact) ...[
                            _Detail(
                              icon: task.category.icon,
                              label: task.category.label(l10n),
                              color: task.category.color(context),
                            ),
                            if (task.subtasks.isNotEmpty)
                              _Detail(
                                icon: Icons.checklist_rounded,
                                label:
                                    '${task.doneSubtasks}/${task.subtasks.length}',
                              ),
                            if (task.isRecurring)
                              const _Detail(icon: Icons.repeat_rounded),
                            if (task.reminderMinutesBefore != null)
                              const _Detail(
                                icon: Icons.notifications_active_outlined,
                              ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on TaskTile {
  /// The long-press day menu: today's top three and "not today".
  Future<void> _showDayMenu(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final today = ref.read(todayProvider);
    final isTop = isTopOn(task, today);
    final isDeferred = isDeferredOn(task, today);
    final controller = ref.read(taskControllerProvider);
    final open = ref.read(openTasksProvider).value ?? const <Task>[];
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                isTop ? Icons.star_rounded : Icons.star_outline_rounded,
              ),
              title: Text(isTop ? l10n.taskRemoveTop : l10n.taskMakeTop),
              onTap: () => Navigator.pop(context, 'top'),
            ),
            ListTile(
              leading: const Icon(Icons.snooze_rounded),
              title: Text(
                isDeferred ? l10n.taskBackToday : l10n.taskNotToday,
              ),
              onTap: () => Navigator.pop(context, 'defer'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (action == null) return;
    if (action == 'top') {
      final ok = await controller.toggleTopToday(task, open);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.taskTopFull)));
      }
    } else if (action == 'defer') {
      if (isDeferred) {
        await controller.restoreForToday(task);
      } else {
        await controller.deferForToday(task);
      }
    }
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, this.label, this.color});

  final IconData icon;
  final String? label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: tint),
        if (label != null) ...[
          const SizedBox(width: 3),
          // Flexible, so a very long label (or a large system font) is cut
          // short rather than pushed off the edge of the screen.
          Flexible(
            child: Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: tint),
            ),
          ),
        ],
      ],
    );
  }
}

/// Wraps a [TaskTile] with swipe actions: swipe from the start edge to
/// complete, from the end edge to delete.
class SwipeableTaskTile extends ConsumerWidget {
  const SwipeableTaskTile({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('swipe-${task.id}'),
      background: _SwipeBackground(
        color: context.colors.success,
        icon: task.isCompleted ? Icons.undo_rounded : Icons.check_rounded,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeBackground(
        color: scheme.error,
        icon: Icons.delete_outline_rounded,
        alignment: AlignmentDirectional.centerEnd,
      ),
      // The action runs here and the swipe is then "cancelled": the row
      // disappears by itself as soon as the database stream emits the new
      // list, which avoids a dismissed widget lingering in the tree.
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await toggleTaskCompletion(context, ref, task);
        } else {
          await deleteTaskWithUndo(context, ref, task);
        }
        return false;
      },
      child: TaskTile(task: task),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: context.colors.onFill(color)),
    );
  }
}
