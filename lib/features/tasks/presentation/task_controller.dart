import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../data/task_reminder_scheduler.dart';
import '../domain/recurrence.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

/// Everything the UI can do to a task.
///
/// Each action updates the database *and* keeps the reminder notifications
/// in step, so screens never have to think about notifications themselves.
class TaskController {
  TaskController(this._repository, this._reminders, this._clock);

  final TaskRepository _repository;
  final TaskReminderScheduler _reminders;
  final DateTime Function() _clock;

  /// Creates a task from just a title (the quick-add bar).
  Future<Task> quickAdd(String title, {DateTime? dueDay}) async {
    final task = Task(
      id: newId(),
      title: title.trim(),
      dueAt: dueDay == null ? null : dateOnly(dueDay),
      createdAt: _clock(),
      sortOrder: await _repository.nextSortOrder(),
    );
    await _repository.save(task);
    return task;
  }

  /// A blank task to pre-fill the editor with.
  Future<Task> draft({String title = '', DateTime? dueDay}) async => Task(
    id: newId(),
    title: title,
    dueAt: dueDay == null ? null : dateOnly(dueDay),
    createdAt: _clock(),
    sortOrder: await _repository.nextSortOrder(),
  );

  Future<void> save(Task task) async {
    await _repository.save(task);
    await _reminders.sync(task);
  }

  /// Adds or removes [task] from today's top three. Returns false when the
  /// top three is already full and the task could not be added.
  Future<bool> toggleTopToday(Task task, List<Task> openTasks) async {
    final today = dateOnly(_clock());
    if (isTopOn(task, today)) {
      await save(task.copyWith(topOnDay: null));
      return true;
    }
    final tops = openTasks.where((t) => isTopOn(t, today)).length;
    if (tops >= 3) return false;
    await save(task.copyWith(topOnDay: today, deferredOnDay: null));
    return true;
  }

  /// Marks [task] "not today": off today's list until tomorrow.
  Future<void> deferForToday(Task task) async {
    final today = dateOnly(_clock());
    await save(task.copyWith(deferredOnDay: today, topOnDay: null));
  }

  /// Brings a deferred task back to today's list.
  Future<void> restoreForToday(Task task) async {
    await save(task.copyWith(deferredOnDay: null));
  }

  /// Ticks [task] off.
  ///
  /// A recurring task immediately gets a fresh copy due on its next
  /// occurrence. The id of that copy is returned so the action can be undone
  /// with [undoComplete].
  Future<String?> complete(Task task) async {
    final now = _clock();
    await _repository.setCompleted(task.id, now);
    await _reminders.cancel(task.id);
    if (!task.isRecurring) return null;

    final next = nextOccurrence(
      recurrence: task.recurrence,
      // A recurring task with no date repeats relative to today.
      from: task.dueAt ?? dateOnly(now),
      today: now,
      weekdays: task.recurrenceWeekdays,
    );
    final copy = task.copyWith(
      id: newId(),
      dueAt: next,
      completedAt: null,
      createdAt: now,
      subtasks: [
        for (final subtask in task.subtasks)
          Subtask(
            id: newId(),
            title: subtask.title,
            sortOrder: subtask.sortOrder,
          ),
      ],
    );
    await save(copy);
    return copy.id;
  }

  /// Reverses [complete]: re-opens the task and removes the copy that was
  /// created for the next occurrence, if there was one.
  Future<void> undoComplete(Task task, String? spawnedId) async {
    if (spawnedId != null) {
      await _repository.softDelete(spawnedId);
      await _reminders.cancel(spawnedId);
    }
    await reopen(task);
  }

  /// Moves a completed task back to the open list.
  Future<void> reopen(Task task) async {
    await _repository.setCompleted(task.id, null);
    await _reminders.sync(task.copyWith(completedAt: null));
  }

  Future<void> delete(Task task) async {
    await _repository.softDelete(task.id);
    await _reminders.cancel(task.id);
  }

  /// Brings back a task removed with [delete].
  Future<void> restore(Task task) async {
    await _repository.restore(task.id);
    await _reminders.sync(task);
  }

  Future<void> moveToQuadrant(Task task, Quadrant quadrant) =>
      _repository.setQuadrant(task.id, quadrant);

  Future<void> reorder(List<String> orderedIds) =>
      _repository.reorder(orderedIds);

  Future<int> clearCompleted() => _repository.deleteCompleted();

  /// Rebuilds every task reminder from the database.
  Future<void> resyncReminders() async =>
      _reminders.resyncAll(await _repository.getOpen());
}
