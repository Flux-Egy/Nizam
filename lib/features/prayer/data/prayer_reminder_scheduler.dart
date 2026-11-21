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
  PrayerReminderScheduler(
    this._gateway, {
    required this._l10n,
    String? Function()? loadSignature,
    void Function(String)? saveSignature,
  }) : _loadSignature = loadSignature,
       _saveSignature = saveSignature;

  /// Keep the signature across app launches, so a restart does not rebuild
  /// every alert either.
  final String? Function()? _loadSignature;
  final void Function(String)? _saveSignature;

  /// Tapping a prayer alert or an adhkar reminder opens the worship tab.
  static const String prayerPayload = '/deen?from=prayer';
  static const String adhkarPayload = '/deen?from=adhkar';

  static const int daysAhead = 7;

  /// Morning adhkar are suggested this long after Fajr begins, evening
  /// adhkar this long after Asr begins.
  static const Duration adhkarDelay = Duration(minutes: 30);

  final NotificationGateway _gateway;
  final AppLocalizations Function() _l10n;

  /// What every alert depends on. When it changes (another city, method,
  /// language or switch), every alert is rebuilt; otherwise only the
  /// difference is scheduled.
  String? _signature;

  /// Brings the prayer and adhkar notifications for the next [daysAhead]
  /// days, starting at [now], in line with [settings].
  ///
  /// Scheduling is costly on Android (the plugin rewrites its whole stored
  /// list on every change, on the UI thread), so this compares what is
  /// already pending with what should be and only adds or removes the
  /// difference. On an ordinary day that is a handful of alerts, not ~100.
  Future<void> resync(AppSettings settings, DateTime now) async {
    final l10n = _l10n();
    final location = settings.prayerLocation;
    final signature = [
      location?.latitude,
      location?.longitude,
      location?.name,
      settings.calculationMethod.name,
      settings.asrMethod.name,
      settings.prayerReminders,
      settings.adhkarReminders,
      l10n.localeName,
      // A full rebuild once a week too, as a safety net: "force stop" on
      // Android drops alarms without the plugin's own list knowing.
      dayKey(startOfWeek(now)),
    ].join('|');

    // Everything that should be pending, by notification id.
    final desired = <int, _Alert>{};
    if (location != null) {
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
            desired[stableNotificationId('prayer:$key:${prayer.name}')] =
                _Alert(
                  channel: NotificationChannel.prayers,
                  title: l10n.prayerReminderTitle(
                    prayerName(l10n, prayer, day),
                  ),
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
          for (final MapEntry(key: slot, value: (at, title))
              in reminders.entries) {
            if (!at.isAfter(now)) continue;
            desired[stableNotificationId('adhkar:$key:$slot')] = _Alert(
              channel: NotificationChannel.adhkar,
              title: title,
              body: l10n.adhkarReminderBody,
              when: at,
              payload: adhkarPayload,
            );
          }
        }
      }
    }

    _signature ??= _loadSignature?.call();
    final rebuild = signature != _signature;
    final pending = {
      ...await _gateway.pendingIds(prayerPayload),
      ...await _gateway.pendingIds(adhkarPayload),
    };
    for (final id in pending) {
      if (rebuild || !desired.containsKey(id)) await _gateway.cancel(id);
    }
    for (final MapEntry(key: id, value: alert) in desired.entries) {
      if (!rebuild && pending.contains(id)) continue;
      await _gateway.scheduleOnce(
        id: id,
        channel: alert.channel,
        title: alert.title,
        body: alert.body,
        when: alert.when,
        payload: alert.payload,
      );
    }
    if (signature != _signature) _saveSignature?.call(signature);
    _signature = signature;
  }
}

class _Alert {
  const _Alert({
    required this.channel,
    required this.title,
    required this.body,
    required this.when,
    required this.payload,
  });

  final NotificationChannel channel;
  final String title;
  final String body;
  final DateTime when;
  final String payload;
}
