import '../../../core/notifications/notification_gateway.dart';
import '../../../core/time/day.dart';
import '../../../l10n/app_localizations.dart';
import '../../prayer/domain/prayer_times.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/health.dart';

/// Smart health reminders: water nudges that stop once you hit your target,
/// and a bedtime reminder anchored to tomorrow's Fajr.
///
/// Both groups are rebuilt wholesale whenever the inputs change (a glass of
/// water is logged, settings change, or the daily resync runs), keyed off
/// their payload prefixes.
class HealthReminderScheduler {
  HealthReminderScheduler(this._gateway, {required this._l10n});

  /// Tapping a water reminder opens the nutrition screen.
  static const String waterPayload = '/home/health/nutrition?from=water';

  /// Tapping the bedtime reminder opens the health screen.
  static const String bedtimePayload = '/home/health?from=bedtime';

  /// Tapping the wind-down reminder opens the routine checklist.
  static const String windDownPayload = '/health/winddown?from=winddown';

  /// Water nudges run in this window, at most one every [minGapMinutes].
  static const int windowStartMinutes = 9 * 60;
  static const int windowEndMinutes = 22 * 60;
  static const int minGapMinutes = 90;

  /// At most this many water nudges are pending at once.
  static const int maxWaterNudges = 4;

  /// The bedtime reminder aims for this much sleep before Fajr.
  static const int sleepMinutesBeforeFajr = 8 * 60;

  final NotificationGateway _gateway;
  final AppLocalizations Function() _l10n;

  /// Reschedules the water nudges for today. No-op when the target is hit,
  /// unset or the day is over, so the reminders genuinely stop when you
  /// drink enough.
  Future<void> resyncWater(
    AppSettings settings,
    DayLog? todayLog,
    DateTime now,
  ) async {
    final l10n = _l10n();
    await _gateway.cancelByPayloadPrefix(waterPayload);
    final target = settings.waterTargetGlasses;
    if (!settings.waterReminders || target <= 0) return;
    final remaining = target - (todayLog?.waterGlasses ?? 0);
    if (remaining <= 0) return;

    final nowMinutes = now.hour * 60 + now.minute;
    var next = nowMinutes + minGapMinutes;
    if (next < windowStartMinutes) next = windowStartMinutes;
    final count = remaining < maxWaterNudges ? remaining : maxWaterNudges;
    final span = windowEndMinutes - next;
    if (span <= 0) return;
    final step = span ~/ count;
    for (var i = 0; i < count; i++) {
      final at = next + step * i;
      if (at >= windowEndMinutes) break;
      await _gateway.scheduleOnce(
        id: stableNotificationId('water/${dayKey(now)}/$i'),
        channel: NotificationChannel.health,
        title: l10n.waterReminderTitle,
        when: DateTime(now.year, now.month, now.day, at ~/ 60, at % 60),
        payload: waterPayload,
        body: l10n.waterReminderBody(remaining),
      );
    }
  }

  /// A daily reminder to start the wind-down routine.
  Future<void> resyncWindDown(AppSettings settings) async {
    final l10n = _l10n();
    await _gateway.cancelByPayloadPrefix(windDownPayload);
    if (!settings.windDownReminder) return;
    await _gateway.scheduleDaily(
      id: stableNotificationId('winddown'),
      channel: NotificationChannel.health,
      title: l10n.windDownReminderTitle,
      minutesOfDay: settings.windDownMinutes,
      payload: windDownPayload,
      body: l10n.windDownReminderBody,
    );
  }

  /// Schedules tonight's bedtime reminder from tomorrow's Fajr, so a full
  /// night of sleep still ends before the prayer. No-op when disabled or
  /// the moment has already passed.
  Future<void> resyncBedtime(
    AppSettings settings,
    PrayerTimes? tomorrowPrayers,
    DateTime now,
  ) async {
    final l10n = _l10n();
    await _gateway.cancelByPayloadPrefix(bedtimePayload);
    final fajr = tomorrowPrayers?.fajr;
    if (!settings.fajrBedtimeReminder || fajr == null) return;
    final bedtime = fajr.subtract(
      const Duration(minutes: sleepMinutesBeforeFajr),
    );
    if (!bedtime.isAfter(now)) return;
    await _gateway.scheduleOnce(
      id: stableNotificationId('bedtime/${dayKey(bedtime)}'),
      channel: NotificationChannel.health,
      title: l10n.bedtimeReminderTitle,
      when: bedtime,
      payload: bedtimePayload,
      body: l10n.bedtimeReminderBody,
    );
  }
}
