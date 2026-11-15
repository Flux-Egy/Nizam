import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/deen/presentation/deen_screen.dart';
import 'package:nizam/core/notifications/notification_gateway.dart';
import 'package:nizam/features/prayer/domain/prayer.dart';
import 'package:nizam/features/prayer/domain/prayer_times.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

import '../support/test_app.dart';

/// The worship tab, end to end, on an in-memory database.
void main() {
  // Wednesday 14 January 2026, 10:00. Whatever the test machine's time zone
  // (UTC or Cairo), Fajr in Cairo has begun by then and Dhuhr has not.
  final now = DateTime(2026, 1, 14, 10);
  const cairo = PrayerLocation(
    name: 'القاهرة',
    latitude: 30.0444,
    longitude: 31.2357,
  );

  testWidgets('pick a city, then prayer times and alerts appear', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now);

    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    expect(find.text('اعرف مواعيد الصلاة'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'اختار مدينتك'));
    await tester.pumpAndSettle();
    expect(find.text('مواعيد الصلاة'), findsOneWidget);

    await tester.tap(find.text('اختار مدينتك'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'إسكندر');
    await tester.pumpAndSettle();
    expect(find.text('القاهرة'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('القاهرة'));
    await tester.pumpAndSettle();

    // Back on the settings page: the city, the Egyptian method and today's
    // times are shown.
    expect(find.text('القاهرة'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الشروق'), 200);
    expect(find.text('الشروق'), findsOneWidget);

    // Alerts for the coming week were scheduled.
    expect(
      app.notifications.all.where(
        (n) => n.channel == NotificationChannel.prayers,
      ),
      isNotEmpty,
    );

    await goBack(tester);
    expect(find.text('الصلاة الجاية'), findsWidgets);
    expect(find.text('صلوات النهارده'), findsOneWidget);
    await scrollPageTo(tester, DeenScreen, find.text('آخر 7 أيام'));

    await disposeNizamApp(tester, app);
  });

  testWidgets('tick Fajr; only prayers that have begun count', (
    tester,
  ) async {
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(prayerLocation: cairo),
    );

    // Home shows today's prayers once a location is set.
    expect(find.text('صلوات النهارده'), findsOneWidget);
    // Fajr has begun and is not logged yet: 0 of 1.
    expect(find.text('صليت 0 من 1'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('علّم إنك صليت').first);
    await tester.pumpAndSettle();

    final rows = await app.db.select(app.db.prayerLogs).get();
    expect(rows.single.prayer, Prayer.fajr);
    expect(rows.single.status, PrayerStatus.onTime);
    expect(find.text('صليت 1 من 1'), findsOneWidget);
    // Prayer is the only thing planned so far, and it is done.
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('الصلاة 1/1'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('log a prayer in congregation from the sheet', (tester) async {
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(prayerLocation: cairo),
    );

    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الفجر').first);
    await tester.pumpAndSettle();
    expect(find.text('صلاة الفجر'), findsOneWidget);

    await tester.tap(find.text('جماعة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('في وقتها'));
    await tester.pumpAndSettle();

    final row = (await app.db.select(app.db.prayerLogs).get()).single;
    expect(row.inCongregation, isTrue);
    expect(find.text('في وقتها، جماعة'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('count a dhikr in the morning adhkar', (tester) async {
    final app = await pumpNizamApp(tester, now: now);

    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    await scrollPageTo(tester, DeenScreen, find.text('أذكار الصباح'));
    await tester.ensureVisible(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();

    final total = find.textContaining('خلصت 0 من');
    expect(total, findsOneWidget);
    // Ayat al-Kursi is said once: one tap completes it.
    await tester.tap(find.textContaining('الحي القيوم'));
    await tester.pumpAndSettle();
    expect(find.textContaining('خلصت 1 من'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });
}
