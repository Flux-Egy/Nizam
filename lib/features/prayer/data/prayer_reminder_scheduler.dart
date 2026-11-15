import '../../../core/notifications/notification_gateway.dart';
import '../../../core/time/day.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/prayer.dart';
import '../domain/prayer_times.dart';
import '../presentation/prayer_labels.dart';

/// Schedules the prayer-time alerts and the morning / evening adhkar
/// reminders.
///
/// Prayer times move by a minute or so every day, so they cannot be a single
/// repeating alarm. Instead the next [daysAhead] days are scheduled as
/// one-off notifications, and the window is rolled forward every time the
/// app starts or returns to the foreground.
class PrayerReminderScheduler {
  PrayerReminderScheduler(this._gateway, {required this._l10n});

  /// Tapping a prayer alert or an adhkar reminder opens the worship tab.
  static const String prayerPayload = '/deen?from=prayer';
  static const String adhkarPayload = '/deen?from=adhkar';

  static const int daysAhead = 7;

  /// Morning adhkar are suggested this long after Fajr begins, evening
  /// adhkar this long after Asr begins.
  static const Duration adhkarDelay = Duration(minutes: 30);

  final NotificationGateway _gateway;
  final AppLocalizations Function() _l10n;

  /// Replaces every prayer and adhkar notification with a fresh schedule
  /// for the next [daysAhead] days, starting at [now].
  Future<void> resync(AppSettings settings, DateTime now) async {
    await _gateway.cancelByPayloadPrefix(prayerPayload);
    await _gateway.cancelByPayloadPrefix(adhkarPayload);
    final location = settings.prayerLocation;
    if (location == null) return;
    if (!settings.prayerReminders && !settings.adhkarReminders) return;

    final l10n = _l10n();
    final today = dateOnly(now);
    for (var offset = 0; offset < daysAhead; offset++) {
      final day = addDays(today, offset);
      final key = dayKey(day);
      final times = PrayerCalculator.compute(
        day,
        location,
        method: settings.calculationMethod,
        asrMethod: settings.asrMethod,
      );

      if (settings.prayerReminders) {
        for (final prayer in Prayer.values) {
          final when = times.of(prayer);
          if (!when.isAfter(now)) continue;
          await _gateway.scheduleOnce(
            id: stableNotificationId('prayer:$key:${prayer.name}'),
            channel: NotificationChannel.prayers,
            title: l10n.prayerReminderTitle(prayerName(l10n, prayer, day)),
            body: l10n.prayerReminderBody(location.name),
            when: when,
            payload: prayerPayload,
          );
        }
      }

      if (settings.adhkarReminders) {
        final reminders = {
          'morning': (times.fajr.add(adhkarDelay), l10n.adhkarMorning),
          'evening': (times.asr.add(adhkarDelay), l10n.adhkarEvening),
        };
        for (final MapEntry(key: slot, value: (when, title))
            in reminders.entries) {
          if (!when.isAfter(now)) continue;
          await _gateway.scheduleOnce(
            id: stableNotificationId('adhkar:$key:$slot'),
            channel: NotificationChannel.adhkar,
            title: title,
            body: l10n.adhkarReminderBody,
            when: when,
            payload: adhkarPayload,
          );
        }
      }
    }
  }
}
