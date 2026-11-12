import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/habits/data/drift_habit_repository.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/features/tasks/data/drift_task_repository.dart';

import 'support/test_app.dart';

/// End-to-end checks that drive the real UI on an in-memory database.
void main() {
  // Wednesday 14 January 2026, 10:00.
  final now = DateTime(2026, 1, 14, 10);

  testWidgets('starts in Arabic, right-to-left, on the Home screen', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now);

    expect(find.text('صباح الفل'), findsOneWidget);
    expect(find.text('سكور يومك'), findsOneWidget);
    expect(find.text('مهام النهارده'), findsOneWidget);
    expect(find.text('عادات النهارده'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('سكور يومك'))),
      TextDirection.rtl,
    );

    await disposeNizamApp(tester, app);
  });

  testWidgets('greets the user by name', (tester) async {
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(displayName: 'عمر'),
    );
    expect(find.text('صباح الفل يا عمر'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });

  testWidgets('quick-add a task, complete it, and undo', (tester) async {
    final app = await pumpNizamApp(tester, now: now);
    final tasks = DriftTaskRepository(app.db);

    await tester.tap(find.text('المهام'));
    await tester.pumpAndSettle();
    expect(find.text('مفيش مهام النهارده'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'حل واجب الفيزياء');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('حل واجب الفيزياء'), findsOneWidget);
    expect(find.text('خلصت 0 من 1'), findsOneWidget);
    final saved = (await tasks.getOpen()).single;
    expect(saved.dueAt, DateTime(2026, 1, 14));

    // Tick it off.
    await tester.tap(find.bySemanticsLabel('خلّص المهمة'));
    await tester.pumpAndSettle();
    expect(find.text('عاش! المهمة خلصت'), findsOneWidget);
    expect(find.text('خلصت كل مهام النهارده!'), findsOneWidget);
    expect(await tasks.getOpen(), isEmpty);

    // It is now under the Completed tab.
    await tester.tap(find.text('خلصت'));
    await tester.pumpAndSettle();
    expect(find.text('حل واجب الفيزياء'), findsOneWidget);

    // Undo from the snackbar re-opens it.
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(await tasks.getOpen(), hasLength(1));

    await disposeNizamApp(tester, app);
  });

  testWidgets('create a task in the editor with priority and category', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now);

    await tester.tap(find.text('المهام'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('مهمة جديدة'));
    await tester.pumpAndSettle();

    // The editor's title field (the quick-add field is still underneath).
    await tester.enterText(
      find.widgetWithText(TextField, 'هتعمل إيه؟'),
      'مراجعة الكيمياء',
    );
    await tester.tap(find.text('عالية'));
    await tester.tap(find.text('مذاكرة'));
    await tester.tap(find.text('مهمة').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    // Saved with today's date (it was opened from the Today tab).
    expect(find.text('مراجعة الكيمياء'), findsOneWidget);

    // Important but not urgent → "schedule it" quadrant of the matrix.
    await tester.tap(find.text('المصفوفة'));
    await tester.pumpAndSettle();
    expect(find.text('مهم مش مستعجل'), findsOneWidget);
    expect(find.text('مراجعة الكيمياء'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('add a suggested habit, tick it, and see the score', (
    tester,
  ) async {
    final app = await pumpNizamApp(tester, now: now);
    final habits = DriftHabitRepository(app.db);

    await tester.tap(find.text('العادات'));
    await tester.pumpAndSettle();
    expect(find.text('ابدأ أول عادة'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('النوم قبل 12'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('النوم قبل 12'), findsOneWidget);
    // The suggestion comes with an 11:15 PM reminder.
    expect(app.notifications.all.single.minutesOfDay, 23 * 60 + 15);

    // Tick today.
    await tester.tap(find.bySemanticsLabel('علّم إنها اتعملت'));
    await tester.pumpAndSettle();
    final logs = await app.db.select(app.db.habitLogs).get();
    expect(logs.single.day, '2026-01-14');
    expect(logs.single.habitId, (await habits.getHabits()).single.id);
    expect(find.text('يوم واحد'), findsOneWidget);

    // Home: the only thing planned today is done → 100%.
    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('يوم مثالي.. عاش يا بطل'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('switching the language to English flips the UI', (tester) async {
    final app = await pumpNizamApp(tester, now: now);

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Appearance'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Appearance'))),
      TextDirection.ltr,
    );

    await disposeNizamApp(tester, app);
  });

  testWidgets('dark theme can be selected', (tester) async {
    final app = await pumpNizamApp(tester, now: now);

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('غامق'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('المظهر'))).brightness,
      Brightness.dark,
    );

    await disposeNizamApp(tester, app);
  });
}
