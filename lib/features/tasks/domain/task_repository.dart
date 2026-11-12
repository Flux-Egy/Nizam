import 'task.dart';

/// Storage contract for tasks. The presentation layer only talks to this
/// interface; the Drift implementation lives in the data layer.
abstract interface class TaskRepository {
  /// Tasks that are not completed yet, ordered by their manual sort order.
  Stream<List<Task>> watchOpen();

  /// Recently completed tasks, newest first.
  Stream<List<Task>> watchCompleted({int limit = 200});

  Future<List<Task>> getOpen();

  Future<Task?> getById(String id);

  /// Inserts or updates [task] together with its subtasks. Subtasks that are
  /// no longer in the list are removed.
  Future<void> save(Task task);

  /// Marks a task done (non-null [completedAt]) or re-opens it (`null`).
  Future<void> setCompleted(String id, DateTime? completedAt);

  /// Moves a task to another Eisenhower quadrant.
  Future<void> setQuadrant(String id, Quadrant quadrant);

  /// Hides the task (it can be brought back with [restore]).
  Future<void> softDelete(String id);

  Future<void> restore(String id);

  /// Persists a new manual order; [orderedIds] lists task ids top to bottom.
  Future<void> reorder(List<String> orderedIds);

  /// Removes every completed task. Returns how many were removed.
  Future<int> deleteCompleted();

  /// A sort order that places a new task after all existing ones.
  Future<int> nextSortOrder();
}
