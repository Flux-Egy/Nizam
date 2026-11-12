// Renders the README screenshots with demo data. It is a tool rather than a
// test, so it lives outside test/ and only runs when asked for:
//
//   flutter test tool/screenshots_test.dart --update-goldens
//
// The images are written to docs/screenshots/.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/app.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/habits/data/drift_habit_repository.dart';
import 'package:nizam/features/habits/domain/habit.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/features/tasks/data/drift_task_repository.dart';
import 'package:nizam/features/tasks/domain/task.dart';

import '../test/support/test_app.dart';
import '../test/support/test_database.dart';

// Wednesday 14 January 2026, 10:00.
final DateTime _now = DateTime(2026, 1, 14, 10);
final DateTime _today = dateOnly(_now);

Future<AppDatabase> _demoDatabase() async {
  final db = createTestDatabase();
  final tasks = DriftTaskRepository(db, clock: () => _now);
  final habits = DriftHabitRepository(db, clock: () => _now);

  final demoTasks = [
    Task(
      id: 't1',
      title: 'حل واجب الفيزياء',
      dueAt: DateTime(2026, 1, 14, 17),
      hasDueTime: true,
      priority: TaskPriority.high,
      category: TaskCategory.study,
      isUrgent: true,
      isImportant: true,
      reminderMinutesBefore: 30,
      createdAt: _now,
      subtasks: const [
        Subtask(id: 's1', title: 'مسائل الباب التاني', isDone: true),
        Subtask(id: 's2', title: 'مراجعة القوانين'),
      ],
    ),
    Task(
      id: 't2',
      title: 'تمرين الجيم (Push)',
      dueAt: DateTime(2026, 1, 14, 19),
      hasDueTime: true,
      priority: TaskPriority.medium,
      category: TaskCategory.gym,
      isImportant: true,
      recurrence: RecurrenceType.weekly,
      createdAt: _now,
    ),
    Task(
      id: 't3',
      title: 'ترتيب الأوضة',
      dueAt: DateTime(2026, 1, 13),
      category: TaskCategory.home,
      isUrgent: true,
      createdAt: _now,
    ),
    Task(
      id: 't4',
      title: 'حفظ سورة الملك',
      dueAt: _today,
      priority: TaskPriority.low,
      category: TaskCategory.deen,
      isImportant: true,
      recurrence: RecurrenceType.daily,
      createdAt: _now,
    ),
    Task(
      id: 't5',
      title: 'مشروع البرمجة: صفحة تسجيل الدخول',
      dueAt: DateTime(2026, 1, 17),
      priority: TaskPriority.high,
      category: TaskCategory.study,
      isImportant: true,
      createdAt: _now,
    ),
    Task(
      id: 't6',
      title: 'امتحان شهر الرياضيات',
      dueAt: DateTime(2026, 1, 20, 9),
      hasDueTime: true,
      priority: TaskPriority.high,
      category: TaskCategory.study,
      isUrgent: true,
      isImportant: true,
      reminderMinutesBefore: 24 * 60,
      createdAt: _now,
    ),
    Task(id: 't7', title: 'أشتري كشكول جديد', createdAt: _now),
    Task(
      id: 't8',
      title: 'مراجعة كلمات الإنجليزي',
      dueAt: _today,
      category: TaskCategory.study,
      createdAt: _now,
    ),
  ];
  for (final (index, task) in demoTasks.indexed) {
    await tasks.save(task.copyWith(sortOrder: index));
  }
  await tasks.setCompleted('t8', DateTime(2026, 1, 14, 8));

  final start = addDays(_today, -80);
  final demoHabits = [
    Habit(
      id: 'h1',
      name: 'قراءة 10 صفحات',
      iconKey: 'book',
      colorValue: 0xFF00897B,
      startDay: start,
      createdAt: _now,
      reminderMinutes: 21 * 60,
    ),
    Habit(
      id: 'h2',
      name: 'الصحيان لصلاة الفجر',
      iconKey: 'sunrise',
      colorValue: 0xFFFFA000,
      startDay: start,
      createdAt: _now,
      sortOrder: 1,
    ),
    Habit(
      id: 'h3',
      name: 'تمرين',
      iconKey: 'dumbbell',
      colorValue: 0xFFE53935,
      frequency: HabitFrequency.timesPerWeek,
      timesPerWeek: 4,
      startDay: start,
      createdAt: _now,
      sortOrder: 2,
    ),
    Habit(
      id: 'h4',
      name: 'شرب 2 لتر مية',
      iconKey: 'water',
      colorValue: 0xFF1E88E5,
      startDay: start,
      createdAt: _now,
      sortOrder: 3,
    ),
    Habit(
      id: 'h5',
      name: 'السهر على الموبايل',
      iconKey: 'phone',
      colorValue: 0xFF546E7A,
      kind: HabitKind.bad,
      startDay: start,
      createdAt: _now,
      sortOrder: 4,
    ),
  ];
  for (final habit in demoHabits) {
    await habits.save(habit);
  }

  // A believable history: mostly done, with a few gaps.
  for (var back = 0; back <= 80; back++) {
    final day = addDays(_today, -back);
    if (back % 11 != 5 && back != 23) await habits.setLogged('h1', day, true);
    if (back != 0 && back % 6 != 2) await habits.setLogged('h2', day, true);
    if (back != 0 && day.weekday.isEven || back % 9 == 3) {
      await habits.setLogged('h3', day, true);
    }
    if (back != 0 && back % 4 != 1) await habits.setLogged('h4', day, true);
  }
  for (final back in [9, 31, 47, 52]) {
    await habits.setLogged('h5', addDays(_today, -back), true);
  }
  return db;
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(NizamApp),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );
}

/// Closes whatever is on top (a bottom sheet or a detail page), as the
/// Android back button would.
Future<void> _goBack(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
}

/// Runs [body] with real shadows. Tests normally draw shadows as solid
/// blocks, which would look wrong in a screenshot.
Future<void> _withRealShadows(Future<void> Function() body) async {
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'Arabic, light theme',
    (tester) => _withRealShadows(() async {
      final app = await pumpNizamApp(
        tester,
        now: _now,
        database: await _demoDatabase(),
        settings: const AppSettings(
          displayName: 'عمر',
          themeMode: AppThemeMode.light,
        ),
      );
      await _shot(tester, 'home');

      await tester.tap(find.text('المهام'));
      await _shot(tester, 'tasks_today');

      await tester.tap(find.text('الجاي'));
      await _shot(tester, 'tasks_upcoming');

      await tester.tap(find.text('المصفوفة'));
      await _shot(tester, 'tasks_matrix');

      await tester.tap(find.text('النهارده').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('حل واجب الفيزياء'));
      await _shot(tester, 'task_editor');
      await _goBack(tester);

      await tester.tap(find.text('العادات'));
      await _shot(tester, 'habits');

      await tester.tap(find.text('قراءة 10 صفحات'));
      await _shot(tester, 'habit_detail');
      await _goBack(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await _shot(tester, 'habit_editor');
      await _goBack(tester);

      await tester.tap(find.text('الإعدادات'));
      await _shot(tester, 'settings');

      await disposeNizamApp(tester, app);
    }),
  );

  testWidgets(
    'Arabic, dark theme',
    (tester) => _withRealShadows(() async {
      final app = await pumpNizamApp(
        tester,
        now: _now,
        database: await _demoDatabase(),
        settings: const AppSettings(
          displayName: 'عمر',
          themeMode: AppThemeMode.dark,
        ),
      );
      await _shot(tester, 'home_dark');
      await tester.tap(find.text('العادات'));
      await _shot(tester, 'habits_dark');
      await disposeNizamApp(tester, app);
    }),
  );

  testWidgets(
    'English',
    (tester) => _withRealShadows(() async {
      final app = await pumpNizamApp(
        tester,
        now: _now,
        database: await _demoDatabase(),
        settings: const AppSettings(
          displayName: 'Omar',
          languageCode: 'en',
          themeMode: AppThemeMode.light,
        ),
      );
      await _shot(tester, 'home_en');
      await disposeNizamApp(tester, app);
    }),
  );
}
