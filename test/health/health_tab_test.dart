import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/core/platform/health_platform.dart';
import 'package:nizam/features/settings/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_health.dart';
import '../support/test_app.dart';

void main() {
  final now = DateTime(2026, 1, 14, 10);

  Future<void> openHealthTab(WidgetTester tester) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('صحتي')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('connect a watch through Health Connect and see the steps', (
    tester,
  ) async {
    final platform = FakeHealthPlatform(
      days: const [
        HealthDayData(date: '2026-01-13', steps: 8500, distanceM: 6200),
        HealthDayData(date: '2026-01-14', steps: 9000, distanceM: 6800, restingHr: 62),
      ],
    );
    final app = await pumpNizamApp(tester, now: now, health: platform);
    await openHealthTab(tester);

    expect(find.text('اربط ساعتك أو عدّاد الخطوات'), findsOneWidget);
    await tester.tap(find.text('اربط دلوقتي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الساعة الذكية وتطبيقات الصحة (هيلث كونكت)'));
    await tester.pumpAndSettle();

    expect(platform.permissionRequests, 1);
    expect(find.text('اتربط! هنجيب خطواتك دلوقتي'), findsOneWidget);
    // Today's steps, the distance, a two-day goal streak and the heart rate.
    expect(find.text('9,000'), findsWidgets);
    expect(find.text('6.8 كم'), findsOneWidget);
    expect(find.text('🔥 2 يوم وصلت هدفك'), findsOneWidget);
    expect(find.text('النبض وانت مرتاح: 62 نبضة/دقيقة'), findsOneWidget);

    final settings = SettingsRepository(await SharedPreferences.getInstance()).load();
    expect(settings.stepSource, 1);
    expect(await app.db.select(app.db.healthDays).get(), hasLength(2));

    // The steps screen, and a new goal.
    await openHealthSection(tester, 'الخطوات');
    expect(find.text('هدف الخطوات اليومي'), findsOneWidget);
    expect(find.text('الساعة الذكية وتطبيقات الصحة (هيلث كونكت)'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });

  testWidgets('without Health Connect it offers to install it', (tester) async {
    final platform = FakeHealthPlatform(
      healthStatus: HealthConnectStatus.unavailable,
    );
    final app = await pumpNizamApp(tester, now: now, health: platform);
    await openHealthTab(tester);
    await tester.tap(find.text('اربط دلوقتي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الساعة الذكية وتطبيقات الصحة (هيلث كونكت)'));
    await tester.pumpAndSettle();

    expect(
      find.text('هيلث كونكت مش موجود. هنفتحلك صفحته عشان تنزّله.'),
      findsOneWidget,
    );
    expect(platform.opened, 1);
    final settings = SettingsRepository(await SharedPreferences.getInstance()).load();
    expect(settings.stepSource, 0);
    await disposeNizamApp(tester, app);
  });

  testWidgets('the phone step sensor works without any other app', (
    tester,
  ) async {
    final platform = FakeHealthPlatform()..sensorTotal = 40000;
    final app = await pumpNizamApp(tester, now: now, health: platform);
    await openHealthTab(tester);
    await tester.tap(find.text('اربط دلوقتي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حسّاس الخطوات في الموبايل'));
    await tester.pumpAndSettle();

    expect(find.text('اتربط! هنجيب خطواتك دلوقتي'), findsOneWidget);
    final settings = SettingsRepository(await SharedPreferences.getInstance()).load();
    expect(settings.stepSource, 2);
    // Settings moved: the gear on Home still opens them.
    await openSettings(tester);
    expect(find.widgetWithText(AppBar, 'الإعدادات'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });
}
