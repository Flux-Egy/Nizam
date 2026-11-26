import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

void main() {
  final now = DateTime(2026, 1, 14, 10);

  testWidgets('a new user goes through the setup, then lands on Home', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now, onboarded: false);
    expect(find.text('أهلاً بيك في نظام 👋'), findsOneWidget);
    expect(find.text('تطوير أحمد بدر'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'أحمد');
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
    }
    // Goals: a Quran wird of 4 pages a day.
    await tester.tap(find.widgetWithText(ChoiceChip, '4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('يلا نبدأ'));
    await tester.pumpAndSettle();

    expect(find.text('صباح الفل يا أحمد'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_done'), isTrue);
    expect(prefs.getString('app_settings'), contains('"quranDailyPages":4'));
    await disposeNizamApp(tester, app);
  });

  testWidgets('the setup can be skipped', (tester) async {
    final app = await pumpNizamApp(tester, now: now, onboarded: false);
    await tester.tap(find.text('تخطّي'));
    await tester.pumpAndSettle();
    expect(find.text('صباح الفل'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });

  testWidgets('About shows the lead developer', (tester) async {
    final app = await pumpNizamApp(tester, now: now);
    await openSettings(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('تطوير أحمد بدر'), 300);
    await tester.ensureVisible(find.text('تطوير أحمد بدر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تطوير أحمد بدر'));
    await tester.pumpAndSettle();
    expect(find.text('أحمد بدر'), findsOneWidget);
    expect(find.text('المطوّر الرئيسي'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });

  testWidgets('a glass of water in one tap from Home', (tester) async {
    final app = await pumpNizamApp(tester, now: now);
    await tester.tap(find.text('كوباية مية'));
    await tester.pumpAndSettle();
    final rows = await app.db.select(app.db.dayLogs).get();
    expect(rows.single.waterGlasses, 1);
    expect(find.text('اتسجلت 💧 (1 النهارده)'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });
}
