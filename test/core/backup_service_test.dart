import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/backup/backup_service.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/theme/theme_options.dart';
import 'package:nizam/features/habits/data/drift_habit_repository.dart';
import 'package:nizam/features/habits/domain/habit.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/features/tasks/data/drift_task_repository.dart';
import 'package:nizam/features/tasks/domain/task.dart';

import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 9);
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  /// Fills [database] with a task (with subtasks) and a logged habit.
  Future<void> seed(AppDatabase database) async {
    final tasks = DriftTaskRepository(database, clock: () => now);
    final habits = DriftHabitRepository(database, clock: () => now);
    await tasks.save(
      Task(
        id: 't1',
        title: 'مذاكرة فيزياء',
        notes: 'الباب التالت',
        dueAt: DateTime(2026, 1, 15, 17, 30),
        hasDueTime: true,
        priority: TaskPriority.high,
        category: TaskCategory.study,
        recurrence: RecurrenceType.weekly,
        reminderMinutesBefore: 30,
        createdAt: now,
        subtasks: const [
          Subtask(id: 's1', title: 'قراءة', isDone: true),
          Subtask(id: 's2', title: 'حل'),
        ],
      ),
    );
    await habits.save(
      Habit(
        id: 'h1',
        name: 'قراءة 10 صفحات',
        iconKey: 'book',
        colorValue: 0xFF00897B,
        startDay: DateTime(2026, 1, 1),
        createdAt: now,
        reminderMinutes: 21 * 60,
      ),
    );
    await habits.setLogged('h1', DateTime(2026, 1, 13), true);
    await habits.setLogged('h1', DateTime(2026, 1, 14), true);
  }

  test('export contains every table and the settings', () async {
    await seed(db);
    final json = await BackupService(db).exportJson(
      settings: const AppSettings(displayName: 'Omar').toJson(),
      now: now,
    );
    final data = jsonDecode(json) as Map<String, Object?>;

    expect(data['app'], 'nizam');
    expect(data['format'], BackupService.formatVersion);
    expect(data['schemaVersion'], db.schemaVersion);
    expect((data['settings']! as Map)['displayName'], 'Omar');

    final tables = data['tables']! as Map<String, Object?>;
    expect(
      tables.keys,
      containsAll(db.allTables.map((t) => t.actualTableName)),
    );
    expect(tables['tasks'], hasLength(1));
    expect(tables['subtasks'], hasLength(2));
    expect(tables['habits'], hasLength(1));
    expect(tables['habit_logs'], hasLength(2));
  });

  test('a backup restores into an empty database unchanged', () async {
    await seed(db);
    final json = await BackupService(db).exportJson(
      settings: const AppSettings(themeStyle: AppThemeStyle.midnight).toJson(),
    );

    final other = createTestDatabase();
    addTearDown(other.close);
    final result = await BackupService(other).restoreJson(json);

    expect(result.rowCount, 6);
    expect(
      AppSettings.fromJson(result.settings).themeStyle,
      AppThemeStyle.midnight,
    );

    final task = (await DriftTaskRepository(other).getOpen()).single;
    expect(task.title, 'مذاكرة فيزياء');
    expect(task.dueAt, DateTime(2026, 1, 15, 17, 30));
    expect(task.priority, TaskPriority.high);
    expect(task.recurrence, RecurrenceType.weekly);
    expect(task.subtasks.map((s) => s.isDone), [true, false]);

    final habits = DriftHabitRepository(other);
    expect((await habits.getHabits()).single.reminderMinutes, 21 * 60);
    expect((await habits.watchLogs().first).of('h1'), {
      '2026-01-13',
      '2026-01-14',
    });
  });

  test('restore replaces what was there before', () async {
    await seed(db);
    final json = await BackupService(db).exportJson(settings: const {});

    // Change things after the backup was taken.
    final tasks = DriftTaskRepository(db, clock: () => now);
    await tasks.softDelete('t1');
    await tasks.save(Task(id: 't2', title: 'Added later', createdAt: now));

    await BackupService(db).restoreJson(json);
    expect((await tasks.getOpen()).map((t) => t.id), ['t1']);
  });

  test('restored rows are marked for sync', () async {
    await seed(db);
    await db
        .update(db.tasks)
        .write(const TasksCompanion(isDirty: Value(false)));
    final json = await BackupService(db).exportJson(settings: const {});

    await BackupService(db).restoreJson(json);
    expect((await db.select(db.tasks).getSingle()).isDirty, isTrue);
  });

  test('watchers are notified after a restore', () async {
    final json = await () async {
      final source = createTestDatabase();
      addTearDown(source.close);
      await seed(source);
      return BackupService(source).exportJson(settings: const {});
    }();

    final emissions = <int>[];
    final subscription = DriftTaskRepository(db)
        .watchOpen()
        .listen((tasks) => emissions.add(tasks.length));
    await pumpEventQueue();
    await BackupService(db).restoreJson(json);
    await pumpEventQueue();
    await subscription.cancel();

    expect(emissions.first, 0);
    expect(emissions.last, 1);
  });

  group('invalid backups', () {
    Future<void> expectError(String json, BackupError error) async {
      await seed(db);
      await expectLater(
        BackupService(db).restoreJson(json),
        throwsA(isA<BackupException>().having((e) => e.error, 'error', error)),
      );
      // The existing data must be untouched.
      expect(await DriftTaskRepository(db).getOpen(), hasLength(1));
    }

    test('rejects text that is not JSON', () {
      return expectError('definitely not json', BackupError.invalidFile);
    });

    test('rejects JSON from another app', () {
      return expectError(
        jsonEncode({'app': 'other', 'format': 1, 'tables': {}}),
        BackupError.invalidFile,
      );
    });

    test('rejects a backup from a newer app version', () {
      return expectError(
        jsonEncode({
          'app': 'nizam',
          'format': 1,
          'schemaVersion': db.schemaVersion + 1,
          'tables': <String, Object?>{},
        }),
        BackupError.newerVersion,
      );
    });

    test('rolls back when a row is malformed', () {
      return expectError(
        jsonEncode({
          'app': 'nizam',
          'format': 1,
          'schemaVersion': db.schemaVersion,
          'tables': {
            'tasks': ['not a row'],
          },
        }),
        BackupError.invalidFile,
      );
    });
  });

  test('unknown tables and columns in a backup are ignored', () async {
    await seed(db);
    final data = jsonDecode(
      await BackupService(db).exportJson(settings: const {}),
    ) as Map<String, Object?>;
    final tables = data['tables']! as Map<String, Object?>;
    tables['from_the_future'] = [
      {'id': 'x'},
    ];
    ((tables['tasks']! as List).single as Map<String, Object?>)['mystery'] = 1;

    final other = createTestDatabase();
    addTearDown(other.close);
    await BackupService(other).restoreJson(jsonEncode(data));
    expect(await DriftTaskRepository(other).getOpen(), hasLength(1));
  });

  test('settings survive a JSON round trip and tolerate junk', () {
    const settings = AppSettings(
      themeStyle: AppThemeStyle.glass,
      accent: 0xFF8E24AA,
      useWallpaperColors: true,
      font: AppFont.tajawal,
      reduceBlur: true,
      languageCode: 'en',
      displayName: 'Omar',
      taskReminders: false,
    );
    final copy = AppSettings.fromJson(
      jsonDecode(jsonEncode(settings.toJson())) as Map<String, Object?>,
    );
    expect(copy.themeStyle, AppThemeStyle.glass);
    expect(copy.accent, 0xFF8E24AA);
    expect(copy.useWallpaperColors, isTrue);
    expect(copy.font, AppFont.tajawal);
    expect(copy.reduceBlur, isTrue);
    expect(copy.languageCode, 'en');
    expect(copy.displayName, 'Omar');
    expect(copy.taskReminders, isFalse);
    expect(copy.habitReminders, isTrue);

    final junk = AppSettings.fromJson(const {
      'themeStyle': 'neon',
      'accent': 'red',
      'font': 'comic',
      'languageCode': 'fr',
      'displayName': 42,
      'taskReminders': 'yes',
    });
    expect(junk.themeStyle, AppThemeStyle.system);
    expect(junk.accent, isNull);
    expect(junk.font, AppFont.cairo);
    expect(junk.languageCode, 'ar');
    expect(junk.displayName, '');
    expect(junk.taskReminders, isTrue);
  });

  test('settings saved before the theme picker are migrated', () {
    AppThemeStyle styleOf(String mode) =>
        AppSettings.fromJson({'themeMode': mode}).themeStyle;
    expect(styleOf('light'), AppThemeStyle.classicLight);
    expect(styleOf('dark'), AppThemeStyle.classicDark);
    expect(styleOf('system'), AppThemeStyle.system);
  });

  test('copyWith can clear the accent', () {
    const settings = AppSettings(accent: 0xFF112233);
    expect(settings.copyWith(accent: null).accent, isNull);
    expect(settings.copyWith(reduceBlur: true).accent, 0xFF112233);
  });
}
