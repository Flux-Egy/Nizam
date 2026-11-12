import 'package:intl/intl.dart';

import '../../../core/notifications/notification_gateway.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/task.dart';

/// Keeps the scheduled reminder notifications in step with the tasks.
class TaskReminderScheduler {
  TaskReminderScheduler(
    this._gateway, {
    required this._isEnabled,
    required this._l10n,
    required this._clock,
  });

  /// Tapping a task reminder opens the tasks tab.
  static const String payload = '/tasks';

  final NotificationGateway _gateway;
  final bool Function() _isEnabled;
  final AppLocalizations Function() _l10n;
  final DateTime Function() _clock;

  static int _idFor(String taskId) => stableNotificationId('task:$taskId');

  /// Cancels the task's old reminder and, if it still needs one, schedules
  /// the new one. Safe to call after any change to the task.
  Future<void> sync(Task task) async {
    await cancel(task.id);
    final at = task.reminderAt;
    if (!_isEnabled() || task.isCompleted || at == null) return;
    if (!at.isAfter(_clock())) return;

    final l10n = _l10n();
    final due = task.dueAt!;
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(due);
    final when = task.hasDueTime
        ? '$date · ${DateFormat.jm(l10n.localeName).format(due)}'
        : date;
    await _gateway.scheduleOnce(
      id: _idFor(task.id),
      channel: NotificationChannel.tasks,
      title: task.title,
      body: l10n.taskReminderBody(when),
      when: at,
      payload: payload,
    );
  }

  Future<void> cancel(String taskId) => _gateway.cancel(_idFor(taskId));

  /// Drops every task reminder and rebuilds them from [openTasks]. Run at
  /// startup, after a restore, and when the reminders switch is flipped.
  Future<void> resyncAll(List<Task> openTasks) async {
    await _gateway.cancelByPayloadPrefix(payload);
    if (!_isEnabled()) return;
    for (final task in openTasks) {
      await sync(task);
    }
  }
}
