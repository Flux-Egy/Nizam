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

  group('only changes what differs', () {
    late _CountingGateway counting;
    late PrayerReminderScheduler diffing;
    setUp(() {
      counting = _CountingGateway();
      diffing = PrayerReminderScheduler(
        counting,
        l10n: () => lookupAppLocalizations(const Locale('ar')),
      );
    });

    test('a second sync with nothing changed schedules nothing', () async {
      const settings = AppSettings(prayerLocation: cairo);
      await diffing.resync(settings, now);
      final first = counting.schedules;
      expect(first, greaterThan(40));

      counting.schedules = 0;
      counting.cancels = 0;
      await diffing.resync(settings, now.add(const Duration(minutes: 5)));
      expect(counting.schedules, 0);
      expect(counting.cancels, lessThanOrEqualTo(1));
    });

    test('the next day adds only the new day', () async {
      const settings = AppSettings(prayerLocation: cairo);
      await diffing.resync(settings, now);
      counting.schedules = 0;
      // Thursday, same week (the week starts on Saturday).
      await diffing.resync(settings, DateTime(2026, 1, 15, 10));
      // One new day: five prayers and two adhkar reminders.
      expect(counting.schedules, lessThanOrEqualTo(7));
    });

    test('changing the city rebuilds every alert', () async {
      await diffing.resync(const AppSettings(prayerLocation: cairo), now);
      final before = counting.schedules;
      counting.schedules = 0;
      await diffing.resync(
        const AppSettings(
          prayerLocation: PrayerLocation(
            name: 'Alexandria',
            latitude: 31.2001,
            longitude: 29.9187,
          ),
        ),
        now,
      );
      expect(counting.schedules, before);
      expect(gatewayBodies(counting), everyElement(contains('Alexandria')));
    });
  });
}

/// Counts how often the scheduler touches the (costly) plugin.
class _CountingGateway extends FakeNotificationGateway {
  int schedules = 0;
  int cancels = 0;

  @override
  Future<void> scheduleOnce({
    required int id,
    required NotificationChannel channel,
    required String title,
    required DateTime when,
    required String payload,
    String? body,
  }) {
    schedules++;
    return super.scheduleOnce(
      id: id,
      channel: channel,
      title: title,
      when: when,
      payload: payload,
      body: body,
    );
  }

  @override
  Future<void> cancel(int id) {
    cancels++;
    return super.cancel(id);
  }
}

/// The bodies of the prayer alerts (adhkar reminders have their own text).
Iterable<String> gatewayBodies(FakeNotificationGateway gateway) => [
  for (final n in gateway.all)
    if (n.channel == NotificationChannel.prayers) n.body ?? '',
];
