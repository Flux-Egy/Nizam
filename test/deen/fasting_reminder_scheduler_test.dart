import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/hijri.dart';
import 'package:nizam/features/deen/data/fasting_reminder_scheduler.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/l10n/app_localizations.dart';

import '../support/fake_notification_gateway.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('schedules Mondays, Thursdays and the next white days', () async {
    final gateway = FakeNotificationGateway();
    final scheduler = FastingReminderScheduler(gateway, l10n: () => l10n);

    await scheduler.resync(const AppSettings(), DateTime(2026, 1, 14, 10));

    final weekly = gateway.all.where((n) => n.weekday != null).toList();
    expect(weekly.map((n) => n.weekday), [DateTime.monday, DateTime.thursday]);

    final oneOffs = gateway.all.where((n) => n.when != null).toList();
    expect(oneOffs.length, FastingReminderScheduler.whiteDaysAhead);
    for (final n in oneOffs) {
      expect(isWhiteDay(hijriOf(n.when!)), isTrue);
      expect(n.when!.isAfter(DateTime(2026, 1, 14)), isTrue);
    }
  });

  test('honours the switches', () async {
    final gateway = FakeNotificationGateway();
    final scheduler = FastingReminderScheduler(gateway, l10n: () => l10n);

    await scheduler.resync(
      const AppSettings(
        fastingMonThuReminders: false,
        fastingWhiteDayReminders: true,
      ),
      DateTime(2026, 1, 14, 10),
    );
    expect(gateway.all.where((n) => n.weekday != null), isEmpty);
    expect(gateway.all.where((n) => n.when != null), isNotEmpty);

    gateway.scheduled.clear();
    await scheduler.resync(
      const AppSettings(
        fastingMonThuReminders: true,
        fastingWhiteDayReminders: false,
      ),
      DateTime(2026, 1, 14, 10),
    );
    expect(gateway.all.where((n) => n.weekday != null).length, 2);
    expect(gateway.all.where((n) => n.when != null), isEmpty);
  });

  test('a resync rebuilds the group instead of duplicating it', () async {
    final gateway = FakeNotificationGateway();
    final scheduler = FastingReminderScheduler(gateway, l10n: () => l10n);

    await scheduler.resync(const AppSettings(), DateTime(2026, 1, 14, 10));
    await scheduler.resync(const AppSettings(), DateTime(2026, 1, 15, 10));

    final ids = gateway.all.map((n) => n.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('schedules the Friday Al-Kahf reminder only when switched on', () async {
    final gateway = FakeNotificationGateway();
    final scheduler = FastingReminderScheduler(gateway, l10n: () => l10n);

    await scheduler.resync(const AppSettings(), DateTime(2026, 1, 14, 10));
    expect(gateway.all.where((n) => n.weekday == DateTime.friday), isEmpty);

    await scheduler.resync(
      const AppSettings(kahfReminder: true),
      DateTime(2026, 1, 14, 10),
    );
    final friday = gateway.all.where((n) => n.weekday == DateTime.friday);
    expect(friday.length, 1);
    expect(friday.single.minutesOfDay, FastingReminderScheduler.kahfMinutesOfDay);
  });
}
