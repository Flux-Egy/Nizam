import '../../../core/notifications/notification_gateway.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/habit.dart';

/// Keeps the repeating habit reminders in step with the habits.
class HabitReminderScheduler {
  HabitReminderScheduler(
    this._gateway, {
    required this._isEnabled,
    required this._l10n,
  });

  /// Tapping a habit reminder opens the habits tab.
  static const String payload = '/habits';

  final NotificationGateway _gateway;
  final bool Function() _isEnabled;
  final AppLocalizations Function() _l10n;

  /// Slot 0 is the daily reminder; slots 1–7 are the per-weekday reminders
  /// of a "specific days" habit.
  static int _idFor(String habitId, int slot) =>
      stableNotificationId('habit:$habitId:$slot');

  Future<void> sync(Habit habit) async {
    await cancel(habit.id);
    final minutes = habit.reminderMinutes;
    if (!_isEnabled() || habit.isArchived || minutes == null) return;

    final l10n = _l10n();
    final body = habit.isGood
        ? l10n.habitReminderBody
        : l10n.habitReminderBodyBad;

    if (habit.isGood && habit.frequency == HabitFrequency.specificDays) {
      for (final weekday in habit.weekdays) {
        await _gateway.scheduleWeekly(
          id: _idFor(habit.id, weekday),
          channel: NotificationChannel.habits,
          title: habit.name,
          body: body,
          weekday: weekday,
          minutesOfDay: minutes,
          payload: payload,
        );
      }
    } else {
      await _gateway.scheduleDaily(
        id: _idFor(habit.id, 0),
        channel: NotificationChannel.habits,
        title: habit.name,
        body: body,
        minutesOfDay: minutes,
        payload: payload,
      );
    }
  }

  Future<void> cancel(String habitId) async {
    for (var slot = 0; slot <= 7; slot++) {
      await _gateway.cancel(_idFor(habitId, slot));
    }
  }

  /// Drops every habit reminder and rebuilds them from [habits].
  Future<void> resyncAll(List<Habit> habits) async {
    await _gateway.cancelByPayloadPrefix(payload);
    if (!_isEnabled()) return;
    for (final habit in habits) {
      await sync(habit);
    }
  }
}
