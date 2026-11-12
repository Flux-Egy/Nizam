import 'habit.dart';

/// Storage contract for habits and their daily logs.
abstract interface class HabitRepository {
  /// Habits in manual order. Archived ones are excluded unless requested.
  Stream<List<Habit>> watchHabits({bool includeArchived = false});

  /// Every logged day, grouped by habit id.
  Stream<LoggedDays> watchLogs();

  Future<List<Habit>> getHabits({bool includeArchived = false});

  Future<void> save(Habit habit);

  /// Adds ([logged] = true) or removes the log of [habitId] on [day].
  Future<void> setLogged(String habitId, DateTime day, bool logged);

  Future<void> setArchived(String id, bool archived);

  /// Removes the habit and its history.
  Future<void> delete(String id);

  /// A sort order that places a new habit after all existing ones.
  Future<int> nextSortOrder();
}
