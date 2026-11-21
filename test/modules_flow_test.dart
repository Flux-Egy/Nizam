import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';
import 'package:nizam/features/prayer/domain/prayer_times.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

import 'support/test_app.dart';

/// Phases 3 to 5, end to end.
void main() {
  final now = DateTime(2026, 1, 14, 10);

  Future<void> openModule(WidgetTester tester, String name) async {
    await scrollPageTo(tester, HomeScreen, find.text(name));
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  testWidgets('water counts towards the score once a target is set', (
    tester,
  ) async {
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(waterTargetGlasses: 2),
    );
    await openHealthSection(tester, 'الأكل والمية');
    await tester.tap(find.byTooltip('كوباية كمان'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('كوباية كمان'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    final rows = await app.db.select(app.db.dayLogs).get();
    expect(rows.single.waterGlasses, 2);

    await goBack(tester);
    // Back on the Health tab; the score is on Home.
    await tester.tap(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('الرئيسية')),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('المية 2/2'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('add a subject and log study time', (tester) async {
    final app = await pumpNizamApp(tester, now: now);
    await openModule(tester, 'المذاكرة');

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'رياضيات');
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('رياضيات'), findsOneWidget);

    await tester.tap(find.text('سجّل وقت مذاكرة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final sessions = await app.db.select(app.db.studySessions).get();
    expect(sessions.single.minutes, 30);
    await disposeNizamApp(tester, app);
  });

  testWidgets('the day plan is built around the prayers', (tester) async {
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(
        prayerLocation: PrayerLocation(
          name: 'القاهرة',
          latitude: 30.0444,
          longitude: 31.2357,
        ),
        studyDailyMinutes: 60,
      ),
    );
    await openModule(tester, 'خطة اليوم');
    expect(find.text('العصر'), findsOneWidget);
    expect(find.text('مذاكرة'), findsWidgets);
    await disposeNizamApp(tester, app);
  });

  testWidgets('log a workout from a template', (tester) async {
    final app = await pumpNizamApp(tester, now: now);
    await openModule(tester, 'الجيم');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Legs (رجل)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final sets = await app.db.select(app.db.workoutSets).get();
    expect(sets, hasLength(15));
    expect(find.text('تمرين واحد الأسبوع ده'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });

  testWidgets('a daily review notification can be switched on', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now);
    await openSettings(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('أهدافي').last);
    await tester.pumpAndSettle();
    final hint = find.text('إشعار بالليل تشوف فيه يومك ونصايح لبكرة');
    await tester.scrollUntilVisible(hint, 200);
    await tester.ensureVisible(hint);
    await tester.pumpAndSettle();
    await tester.tap(find.text('إشعار بالليل تشوف فيه يومك ونصايح لبكرة'));
    await tester.pumpAndSettle();
    final review = app.notifications.all.singleWhere(
      (n) => n.payload == '/home/stats',
    );
    expect(review.minutesOfDay, 21 * 60 + 30);
    await disposeNizamApp(tester, app);
  });

  testWidgets('browse the exercise library and jump with its index', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now);
    await openModule(tester, 'الجيم');
    await tester.tap(find.byTooltip('مكتبة التمارين'));
    await tester.pumpAndSettle();

    // Filter to the back, open pull-ups.
    await tester.tap(find.widgetWithText(ChoiceChip, 'ضهر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عقلة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('اسحب لحد ما دقنك'), findsOneWidget);
    expect(find.text('1 من 10'), findsOneWidget);

    // The thumbnail strip jumps straight to another exercise.
    final strip = find.byKey(const ValueKey('exercise-index'));
    await tester.tap(
      find.descendant(of: strip, matching: find.byType(GestureDetector)).at(2),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 من 10'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('a calisthenics workout from the library burns calories', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now);
    await openModule(tester, 'الجيم');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'كاليسثنكس');
    // Press "from the library" (its layout is checked by the screenshots).
    tester
        .widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text('تمرين من المكتبة'),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          ),
        )
        .onPressed!();
    await tester.pumpAndSettle();
    await tester.tap(find.text('عقلة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ضيفه للتمرين'));
    await tester.pumpAndSettle();

    expect(find.textContaining('اتحرقت'), findsOneWidget);
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final sets = await app.db.select(app.db.workoutSets).get();
    expect(sets, hasLength(3));
    expect(sets.every((s) => s.exerciseId == 'Pullups'), isTrue);
    final workout = (await app.db.select(app.db.workouts).get()).single;
    expect(workout.calories, greaterThan(0));
    await disposeNizamApp(tester, app);
  });

  testWidgets('log a run on the activity screen', (tester) async {
    final app = await pumpNizamApp(tester, now: now);
    await openHealthSection(tester, 'النشاط والجسم');
    await tester.tap(find.text('سجّل نشاط'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'جري'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final activity = (await app.db.select(app.db.activities).get()).single;
    // 30 minutes of running at the default 70 kg.
    expect(activity.calories, 343);
    expect(find.text('343 سعرة اتحرقت'), findsWidgets);
    await disposeNizamApp(tester, app);
  });
}
