import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../data/habit_reminder_scheduler.dart';
import '../domain/habit.dart';
import '../domain/habit_repository.dart';

/// Everything the UI can do to a habit. Keeps reminders in step with the
/// database, like `TaskController` does for tasks.
class HabitController {
  HabitController(this._repository, this._reminders, this._clock);

  final HabitRepository _repository;
  final HabitReminderScheduler _reminders;
  final DateTime Function() _clock;

  /// A blank habit to pre-fill the editor with.
  Future<Habit> draft() async {
    final now = _clock();
    return Habit(
      id: newId(),
      name: '',
      iconKey: 'star',
      colorValue: 0xFF0E8A6E,
      startDay: dateOnly(now),
      createdAt: now,
      sortOrder: await _repository.nextSortOrder(),
    );
  }

  Future<void> save(Habit habit) async {
    await _repository.save(habit);
    await _reminders.sync(habit);
  }

  /// Flips the log of [habit] on [day]: done ↔ not done for a good habit,
  /// slipped ↔ clean for a bad one. Returns the new state.
  Future<bool> toggle(Habit habit, DateTime day, {required bool logged}) async {
    await _repository.setLogged(habit.id, dateOnly(day), !logged);
    return !logged;
  }

  Future<void> setArchived(Habit habit, bool archived) async {
    await _repository.setArchived(habit.id, archived);
    await _reminders.sync(habit.copyWith(isArchived: archived));
  }

  Future<void> delete(Habit habit) async {
    await _repository.delete(habit.id);
    await _reminders.cancel(habit.id);
  }

  /// Rebuilds every habit reminder from the database.
  Future<void> resyncReminders() async =>
      _reminders.resyncAll(await _repository.getHabits());
}
