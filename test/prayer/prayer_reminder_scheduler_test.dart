import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/notifications/notification_gateway.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/prayer/data/prayer_reminder_scheduler.dart';
import 'package:nizam/features/prayer/domain/prayer.dart';
import 'package:nizam/features/prayer/domain/prayer_times.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/l10n/app_localizations.dart';

import '../support/fake_notification_gateway.dart';

void main() {
  const cairo = PrayerLocation(
    name: 'القاهرة',
    latitude: 30.0444,
    longitude: 31.2357,
  );
  final now = DateTime(2026, 1, 14, 10);
  late FakeNotificationGateway gateway;
  late PrayerReminderScheduler scheduler;

  setUp(() {
    gateway = FakeNotificationGateway();
    scheduler = PrayerReminderScheduler(
      gateway,
      l10n: () => lookupAppLocalizations(const Locale('ar')),
    );
  });

  /// The prayer times still to come in the scheduling window.
  List<DateTime> upcomingPrayers() => [
    for (var d = 0; d < PrayerReminderScheduler.daysAhead; d++)
      for (final prayer in Prayer.values)
        PrayerCalculator.compute(addDays(DateTime(2026, 1, 14), d), cairo)
            .of(prayer),
  ].where((t) => t.isAfter(now)).toList();

  test('nothing is scheduled without a location', () async {
    await scheduler.resync(const AppSettings(), now);
    expect(gateway.all, isEmpty);
  });

  test('schedules every prayer of the coming week, in the future', () async {
    await scheduler.resync(
      const AppSettings(prayerLocation: cairo, adhkarReminders: false),
      now,
    );
    final prayers = gateway.all;
    expect(prayers.map((n) => n.when).toSet(), upcomingPrayers().toSet());
    expect(
      prayers.every((n) => n.channel == NotificationChannel.prayers),
      isTrue,
    );
    expect(
      prayers.every((n) => n.payload == PrayerReminderScheduler.prayerPayload),
      isTrue,
    );
    expect(prayers.first.body, 'حسب توقيت القاهرة');
  });

  test('adds morning and evening adhkar reminders', () async {
    await scheduler.resync(
      const AppSettings(prayerLocation: cairo, prayerReminders: false),
      now,
    );
    final adhkar = gateway.all;
    expect(adhkar.every((n) => n.channel == NotificationChannel.adhkar), true);
    // Two a day for a week, minus this morning's, which has passed.
    final morningPassed = PrayerCalculator.compute(now, cairo).fajr
        .add(PrayerReminderScheduler.adhkarDelay)
        .isBefore(now);
    expect(
      adhkar,
      hasLength(PrayerReminderScheduler.daysAhead * 2 - (morningPassed ? 1 : 0)),
    );
    expect(adhkar.map((n) => n.title).toSet(), {'أذكار الصباح', 'أذكار المساء'});
  });

  test('resync replaces the old schedule', () async {
    const settings = AppSettings(prayerLocation: cairo);
    await scheduler.resync(settings, now);
    final first = gateway.all.length;
    await scheduler.resync(settings, now);
    expect(gateway.all, hasLength(first));

    await scheduler.resync(
      settings.copyWith(prayerReminders: false, adhkarReminders: false),
      now,
    );
    expect(gateway.all, isEmpty);
  });

  test('Friday Dhuhr is announced as Jumuah', () async {
    await scheduler.resync(
      const AppSettings(prayerLocation: cairo, adhkarReminders: false),
      now,
    );
    // Friday 16 January 2026.
    final friday = PrayerCalculator.compute(DateTime(2026, 1, 16), cairo);
    final jumuah = gateway.all.singleWhere((n) => n.when == friday.dhuhr);
    expect(jumuah.title, 'حان الآن موعد صلاة الجمعة');
  });
}
