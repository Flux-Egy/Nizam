import '../../../core/notifications/notification_gateway.dart';
import '../../../core/time/day.dart';
import '../../../core/time/hijri.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/domain/app_settings.dart';

/// Reminders for the voluntary fasts: every Monday and Thursday, and the
/// three "white days" (13-15) of each hijri month.
///
/// Mondays and Thursdays are weekly repeats; the white days follow the
/// hijri calendar, so the next few are scheduled as one-off notifications
/// and the window is rolled forward on the daily reminder resync.
class FastingReminderScheduler {
  FastingReminderScheduler(this._gateway, {required this._l10n});

  /// Tapping a fasting reminder opens the worship tab.
  static const String payload = '/deen?from=fasting';

  /// White days are scheduled this far ahead.
  static const int whiteDaysAhead = 6;

  /// Notification time: 6:00, early enough to plan the day's fast.
  static const int minutesOfDay = 6 * 60;

  static const int _mondayId = 7101;
  static const int _thursdayId = 7104;
  static const int _fridayKahfId = 7105;

  /// Friday reminder time: 9:00.
  static const int kahfMinutesOfDay = 9 * 60;
  static const int _whiteBaseId = 7200;

  final NotificationGateway _gateway;
  final AppLocalizations Function() _l10n;

  /// Rebuilds the fasting notifications from [settings].
  ///
  /// The whole group is cheap (2 weekly + a handful of one-offs), so it is
  /// cancelled and re-created rather than diffed.
  Future<void> resync(AppSettings settings, DateTime now) async {
    final l10n = _l10n();
    await _gateway.cancelByPayloadPrefix(payload);
    final today = dateOnly(now);

    if (settings.fastingMonThuReminders) {
      await _gateway.scheduleWeekly(
        id: _mondayId,
        channel: NotificationChannel.fasting,
        title: l10n.fastingMonThuTitle,
        weekday: DateTime.monday,
        minutesOfDay: minutesOfDay,
        payload: payload,
        body: l10n.fastingMonThuBody,
      );
      await _gateway.scheduleWeekly(
        id: _thursdayId,
        channel: NotificationChannel.fasting,
        title: l10n.fastingMonThuTitle,
        weekday: DateTime.thursday,
        minutesOfDay: minutesOfDay,
        payload: payload,
        body: l10n.fastingMonThuBody,
      );
    }

    if (settings.kahfReminder) {
      await _gateway.scheduleWeekly(
        id: _fridayKahfId,
        channel: NotificationChannel.adhkar,
        title: l10n.kahfReminderTitle,
        weekday: DateTime.friday,
        minutesOfDay: kahfMinutesOfDay,
        payload: payload,
        body: l10n.kahfReminderBody,
      );
    }

    if (settings.fastingWhiteDayReminders) {
      final days = nextWhiteDays(today, whiteDaysAhead);
      for (var i = 0; i < days.length; i++) {
        await _gateway.scheduleOnce(
          id: _whiteBaseId + i,
          channel: NotificationChannel.fasting,
          title: l10n.fastingWhiteTitle,
          when: DateTime(days[i].year, days[i].month, days[i].day, 6),
          payload: payload,
          body: l10n.fastingWhiteBody,
        );
      }
    }
  }
}
