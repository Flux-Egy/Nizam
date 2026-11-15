import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/quran/data/mushaf.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

import '../support/test_app.dart';

void main() {
  final now = DateTime(2026, 1, 14, 10);

  testWidgets('log today\'s wird and see it in the score', (tester) async {
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(quranDailyPages: 4),
    );

    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('سجّل قراءة'));
    await tester.pumpAndSettle();
    expect(find.text('قريت 0 من 4 صفحة النهارده'), findsOneWidget);

    await tester.tap(find.text('سجّل قراءة'));
    await tester.pumpAndSettle();
    expect(find.text('قريت كام صفحة؟'), findsOneWidget);
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final rows = await app.db.select(app.db.quranReadings).get();
    expect((rows.single.fromPage, rows.single.toPage), (1, 4));
    expect(find.text('قريت 4 من 4 صفحة النهارده'), findsOneWidget);

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('القرآن 4/4'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('choose a daily goal on the Quran screen', (tester) async {
    final app = await pumpNizamApp(tester, now: now);

    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('حدد وِرد يومي عشان تتابعه'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حدد وِرد يومي عشان تتابعه'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '20'));
    await tester.pumpAndSettle();
    expect(
      find.text('20 صفحة في اليوم = ختمة كل 31 يوم تقريبًا'),
      findsOneWidget,
    );

    await disposeNizamApp(tester, app);
  });

  testWidgets('open the mushaf, read page 1 and log it', (tester) async {
    // Read the bundled files for real, outside the test's fake clock.
    final mushaf = (await tester.runAsync(() => Mushaf.load(rootBundle)))!;
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(quranDailyPages: 2, quranReaderMode: 0),
      mushaf: mushaf,
    );
    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('افتح المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('افتح المصحف'));
    await tester.pumpAndSettle();

    expect(find.text('سُورَةُ الفاتحة'), findsOneWidget);
    await tester.tap(find.text('قريت لحد هنا'));
    await tester.pumpAndSettle();
    final rows = await app.db.select(app.db.quranReadings).get();
    expect((rows.single.fromPage, rows.single.toPage), (1, 1));

    await disposeNizamApp(tester, app);
  });

  testWidgets('jump to any juz from the reader index', (tester) async {
    final mushaf = (await tester.runAsync(() => Mushaf.load(rootBundle)))!;
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(quranReaderMode: 0),
      mushaf: mushaf,
    );
    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('افتح المصحف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('افتح المصحف'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('روح لصفحة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '30'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '30'));
    await tester.pumpAndSettle();
    // Juz 30 starts on page 582 (An-Naba).
    expect(find.textContaining('ص 582'), findsOneWidget);
    expect(find.text('سُورَةُ النبإ'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });
}
