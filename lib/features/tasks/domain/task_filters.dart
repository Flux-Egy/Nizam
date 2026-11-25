import '../../../core/time/day.dart';
import 'task.dart';

/// Pure helpers that slice the open-task list into the different views.
/// Keeping them here (instead of in SQL) makes them trivial to unit-test.
abstract final class TaskFilters {
  /// Open tasks due today or already overdue, in manual order.
  static List<Task> today(List<Task> open, DateTime today) {
    final day = dateOnly(today);
    return open.where((t) {
      if (isDeferredOn(t, day)) return false;
      final due = t.dueDay;
      return due != null && !due.isAfter(day);
    }).toList();
  }

  /// Open tasks due after today, soonest first. Undated tasks come last.
  static List<Task> upcoming(List<Task> open, DateTime today) {
    final day = dateOnly(today);
    final dated =
        open.where((t) => t.dueDay != null && t.dueDay!.isAfter(day)).toList()
          ..sort((a, b) {
            final byDate = a.dueAt!.compareTo(b.dueAt!);
            return byDate != 0 ? byDate : a.sortOrder.compareTo(b.sortOrder);
          });
    final undated = open.where((t) => t.dueAt == null);
    return [...dated, ...undated];
  }

  /// Groups [upcoming] tasks by day. Undated tasks are under the `null` key.
  /// Insertion order of the map follows the input order.
  static Map<DateTime?, List<Task>> groupByDay(List<Task> tasks) {
    final groups = <DateTime?, List<Task>>{};
    for (final task in tasks) {
      groups.putIfAbsent(task.dueDay, () => []).add(task);
    }
    return groups;
  }

  /// Open tasks in the given Eisenhower [quadrant], most pressing first.
  static List<Task> inQuadrant(List<Task> open, Quadrant quadrant) {
    return open.where((t) => t.quadrant == quadrant).toList()
      ..sort(_byPriorityThenDue);
  }

  /// Tasks completed on [day].
  static List<Task> completedOn(List<Task> completed, DateTime day) {
    return completed
        .where((t) => t.completedAt != null && isSameDay(t.completedAt!, day))
        .toList();
  }

  static int _byPriorityThenDue(Task a, Task b) {
    final byPriority = b.priority.index.compareTo(a.priority.index);
    if (byPriority != 0) return byPriority;
    final aDue = a.dueAt, bDue = b.dueAt;
    if (aDue == null && bDue == null) return a.sortOrder.compareTo(b.sortOrder);
    if (aDue == null) return 1;
    if (bDue == null) return -1;
    return aDue.compareTo(bDue);
  }
}
