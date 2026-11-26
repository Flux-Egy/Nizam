import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../domain/task.dart';
import '../domain/task_filters.dart';
import 'task_labels.dart';
import 'task_providers.dart';
import 'widgets/eisenhower_matrix.dart';
import 'widgets/quick_add_bar.dart';
import 'widgets/task_tile.dart';

/// The To-Do module: Today, Upcoming, Eisenhower matrix and Completed.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  static const int _todayTab = 0;
  static const int _completedTab = 3;

  late final TabController _tabs = TabController(length: 4, vsync: this)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tasksTitle),
        bottom: TabBar(
          controller: _tabs,
          // Tighter than the default so four Arabic labels fit a 360dp
          // screen without being clipped.
          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
          tabs: [
            Tab(text: l10n.tabToday),
            Tab(text: l10n.tabUpcoming),
            Tab(text: l10n.tabMatrix),
            Tab(text: l10n.tabCompleted),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabs,
              // Horizontal swipes belong to the task rows (complete/delete),
              // so the tabs are switched by tapping only.
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                _TodayView(),
                _UpcomingView(),
                EisenhowerMatrix(),
                _CompletedView(),
              ],
            ),
          ),
          // Nothing to add on the Completed tab.
          if (_tabs.index != _completedTab)
            QuickAddBar(dueDay: _tabs.index == _todayTab ? today : null),
        ],
      ),
    );
  }
}

/// Today's (and overdue) tasks, in a list that can be dragged to reorder.
class _TodayView extends ConsumerStatefulWidget {
  const _TodayView();

  @override
  ConsumerState<_TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends ConsumerState<_TodayView> {
  /// The order the user just dragged the list into. Shown immediately so the
  /// row does not jump back while the database write is in flight.
  List<String>? _pendingOrder;

  List<Task> _applyPendingOrder(List<Task> tasks) {
    final order = _pendingOrder;
    if (order == null) return tasks;
    final position = {for (final (i, id) in order.indexed) id: i};
    return [...tasks]..sort(
      (a, b) => (position[a.id] ?? order.length).compareTo(
        position[b.id] ?? order.length,
      ),
    );
  }

  void _onReorder(List<Task> tasks, int oldIndex, int newIndex) {
    final ids = tasks.map((t) => t.id).toList();
    ids.insert(newIndex, ids.removeAt(oldIndex));
    setState(() => _pendingOrder = ids);
    ref.read(taskControllerProvider).reorder(ids);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Once the database reports the new order, drop the local override.
    ref.listen(todayTasksProvider, (_, _) {
      if (_pendingOrder != null) setState(() => _pendingOrder = null);
    });
    final doneToday = ref.watch(completedTodayProvider).value?.length ?? 0;

    return AsyncView(
      value: ref.watch(todayTasksProvider),
      data: (loaded) {
        final tasks = _applyPendingOrder(loaded);
        if (tasks.isEmpty) {
          return EmptyState(
            icon: doneToday > 0
                ? Icons.celebration_rounded
                : Icons.wb_sunny_rounded,
            title: doneToday > 0
                ? l10n.todayAllDoneTitle
                : l10n.todayEmptyTitle,
            message: doneToday > 0
                ? l10n.todayAllDoneMessage(doneToday)
                : l10n.todayEmptyMessage,
          );
        }
        final tops = ref.watch(topTodayProvider);
        final deferred = ref.watch(deferredTodayProvider);
        return Column(
          children: [
            _DayProgress(done: doneToday, total: doneToday + tasks.length),
            if (tops.isNotEmpty)
              _TopStrip(titles: [for (final t in tops) t.title]),
            if (deferred.isNotEmpty) _DeferredSection(tasks: deferred),
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                itemCount: tasks.length,
                onReorderItem: (oldIndex, newIndex) =>
                    _onReorder(tasks, oldIndex, newIndex),
                proxyDecorator: (child, _, _) => Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(16),
                  child: child,
                ),
                itemBuilder: (context, index) => Padding(
                  key: ValueKey(tasks[index].id),
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: SwipeableTaskTile(task: tasks[index]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "3 of 7 done" bar above today's list.
class _DayProgress extends StatelessWidget {
  const _DayProgress({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.tasksProgress(done, total),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: total == 0 ? 0 : done / total),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) =>
                  LinearProgressIndicator(value: value, minHeight: 8),
            ),
          ),
        ],
      ),
    );
  }
}

/// Future tasks grouped by day, then tasks with no date.
class _UpcomingView extends ConsumerWidget {
  const _UpcomingView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);

    return AsyncView(
      value: ref.watch(upcomingTasksProvider),
      data: (tasks) {
        if (tasks.isEmpty) {
          return EmptyState(
            icon: Icons.event_available_rounded,
            title: l10n.upcomingEmptyTitle,
            message: l10n.upcomingEmptyMessage,
          );
        }
        final groups = TaskFilters.groupByDay(tasks);
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          children: [
            for (final entry in groups.entries) ...[
              _GroupHeader(
                entry.key == null
                    ? l10n.noDate
                    : formatDay(l10n, entry.key!, today),
              ),
              for (final task in entry.value)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: SwipeableTaskTile(task: task),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// Finished tasks, newest first. Untick one to bring it back.
class _CompletedView extends ConsumerWidget {
  const _CompletedView();

  Future<void> _clearAll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearCompletedTitle),
        content: Text(l10n.clearCompletedMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(taskControllerProvider).clearCompleted();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncView(
      value: ref.watch(completedTasksProvider),
      data: (tasks) {
        if (tasks.isEmpty) {
          return EmptyState(
            icon: Icons.task_alt_rounded,
            title: l10n.completedEmptyTitle,
            message: l10n.completedEmptyMessage,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          itemCount: tasks.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => _clearAll(context, ref),
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: Text(l10n.clearCompleted),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: SwipeableTaskTile(task: tasks[index - 1]),
            );
          },
        );
      },
    );
  }
}

/// The "top 3 today" strip above the list.
class _TopStrip extends StatelessWidget {
  const _TopStrip({required this.titles});

  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
      child: Row(
        children: [
          Icon(Icons.star_rounded, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${context.l10n.taskTopToday}: ${titles.join(' · ')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The "not today" section: deferred tasks with a way back.
class _DeferredSection extends ConsumerWidget {
  const _DeferredSection({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.tasksNotToday(tasks.length),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          for (final task in tasks)
            InkWell(
              onTap: () =>
                  ref.read(taskControllerProvider).restoreForToday(task),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
