import '../../../core/notifications/notification_gateway.dart';
import '../../../l10n/app_localizations.dart';

/// Keeps the single daily "risky hour" nudge in step with the log.
///
/// The hour comes from the user's own urges (see [reminderMinuteFor]), so the
/// reminder moves as his pattern changes instead of firing at a fixed time
/// that means nothing.
class RecoveryReminderScheduler {
  RecoveryReminderScheduler(
    this._gateway, {
    required this._isEnabled,
    required this._l10n,
  });

  /// Tapping the reminder opens the recovery hub.
  static const String payload = '/home/recovery';

  static final int _id = stableNotificationId('recovery:risky-hour');

  final NotificationGateway _gateway;
  final bool Function() _isEnabled;
  final AppLocalizations Function() _l10n;

  Future<void> sync({required int minutesOfDay}) async {
    if (!_isEnabled()) {
      await _gateway.cancel(_id);
      return;
    }
    final l10n = _l10n();
    await _gateway.scheduleDaily(
      id: _id,
      channel: NotificationChannel.recovery,
      title: l10n.recoveryTitle,
      body: l10n.recoveryNightReminderHint,
      minutesOfDay: minutesOfDay,
      payload: payload,
    );
  }

  Future<void> cancel() => _gateway.cancel(_id);
}
