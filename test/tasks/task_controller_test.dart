import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/notifications/notification_gateway.dart';
import 'package:nizam/core/time/date_formatting.dart';
import 'package:nizam/features/tasks/data/drift_task_repository.dart';
import 'package:nizam/features/tasks/data/task_reminder_scheduler.dart';
import 'package:nizam/features/tasks/domain/task.dart';
import 'package:nizam/features/tasks/presentation/task_controller.dart';
import 'package:nizam/l10n/app_localizations.dart';

import '../support/fake_notification_gateway.dart';
import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftTaskRepository repository;
  late FakeNotificationGateway gateway;
  late TaskController controller;
  late bool remindersEnabled;

  // Saturday 10 January 2026, 9:00.
  final now = DateTime(2026, 1, 10, 9);

  setUpAll(initializeDateFormatting);

  setUp(() {
    db = createTestDatabase();
    repository = DriftTaskRepository(db, clock: () => now);
    gateway = FakeNotificationGateway();
    remindersEnabled = true;
    controller = TaskController(
      repository,
      TaskReminderScheduler(
        gateway,
        isEnabled: () => remindersEnabled,
        l10n: () => lookupAppLocalizations(const Locale('en')),
        clock: () => now,
      ),
      () => now,
    );
  });

  tearDown(() => db.close());

  Future<Task> timedTask({int? reminder = 30}) async {
    final draft = await controller.draft(title: 'Physics revision');
    final task = draft.copyWith(
      dueAt: DateTime(2026, 1, 10, 18),
      hasDueTime: true,
      reminderMinutesBefore: reminder,
    );
    await controller.save(task);
    return task;
  }

  test('quickAdd creates an open task due on the given day', () async {
    await controller.quickAdd('  Buy notebook ', dueDay: now);
    final task = (await repository.getOpen()).single;
    expect(task.title, 'Buy notebook');
    expect(task.dueAt, DateTime(2026, 1, 10));
    expect(task.hasDueTime, isFalse);
  });

  test('new tasks are appended after existing ones', () async {
    await controller.quickAdd('First');
    await controller.quickAdd('Second');
    expect((await repository.getOpen()).map((t) => t.title), [
      'First',
      'Second',
    ]);
  });

  group('reminders', () {
    test('saving a task with a reminder schedules one notification', () async {
      await timedTask();
      final notification = gateway.all.single;
      expect(notification.channel, NotificationChannel.tasks);
      expect(notification.title, 'Physics revision');
      expect(notification.when, DateTime(2026, 1, 10, 17, 30));
      expect(notification.payload, '/tasks');
      expect(notification.body, contains('6:00'));
    });

    test('editing the task replaces its reminder', () async {
      final task = await timedTask();
      await controller.save(task.copyWith(reminderMinutesBefore: 60));
      expect(gateway.all.single.when, DateTime(2026, 1, 10, 17));
    });

    test('removing the reminder cancels the notification', () async {
      final task = await timedTask();
      await controller.save(task.copyWith(reminderMinutesBefore: null));
      expect(gateway.all, isEmpty);
    });

    test('reminders in the past are not scheduled', () async {
      final draft = await controller.draft(title: 'Late');
      await controller.save(
        draft.copyWith(
          dueAt: DateTime(2026, 1, 10, 8),
          hasDueTime: true,
          reminderMinutesBefore: 0,
        ),
      );
      expect(gateway.all, isEmpty);
    });

    test('completing or deleting cancels, undo restores', () async {
      final task = await timedTask();

      await controller.complete(task);
      expect(gateway.all, isEmpty);
      await controller.undoComplete(task, null);
      expect(gateway.all, hasLength(1));

      await controller.delete(task);
      expect(gateway.all, isEmpty);
      await controller.restore(task);
      expect(gateway.all, hasLength(1));
    });

    test(
      'nothing is scheduled while task reminders are switched off',
      () async {
        remindersEnabled = false;
        await timedTask();
        expect(gateway.all, isEmpty);
      },
    );

    test('resync rebuilds reminders and leaves other modules alone', () async {
      await timedTask();
      // A notification from another module, plus a stale task reminder.
      await gateway.scheduleDaily(
        id: 1,
        channel: NotificationChannel.habits,
        title: 'Habit',
        minutesOfDay: 600,
        payload: '/habits',
      );
      await gateway.scheduleOnce(
        id: 2,
        channel: NotificationChannel.tasks,
        title: 'Stale',
        when: now.add(const Duration(hours: 1)),
        payload: '/tasks',
      );

      await controller.resyncReminders();
      expect(gateway.all.map((n) => n.title).toSet(), {
        'Habit',
        'Physics revision',
      });

      remindersEnabled = false;
      await controller.resyncReminders();
      expect(gateway.all.single.title, 'Habit');
    });
  });

  group('recurring tasks', () {
    Future<Task> dailyTask() async {
      final draft = await controller.draft(title: 'Read Quran');
      final task = draft.copyWith(
        dueAt: DateTime(2026, 1, 10, 6),
        hasDueTime: true,
        recurrence: RecurrenceType.daily,
        reminderMinutesBefore: 0,
        priority: TaskPriority.high,
        subtasks: const [Subtask(id: 's1', title: 'One page', isDone: true)],
      );
      await controller.save(task);
      return task;
    }

    test('completing creates the next occurrence', () async {
      final task = await dailyTask();
      final spawnedId = await controller.complete(task);

      final next = (await repository.getOpen()).single;
      expect(next.id, spawnedId);
      expect(next.id, isNot(task.id));
      expect(next.title, 'Read Quran');
      expect(next.dueAt, DateTime(2026, 1, 11, 6));
      expect(next.recurrence, RecurrenceType.daily);
      expect(next.priority, TaskPriority.high);
      // Subtasks start unticked again, with ids of their own.
      expect(next.subtasks.single.isDone, isFalse);
      expect(next.subtasks.single.id, isNot('s1'));

      final done = (await repository.watchCompleted().first).single;
      expect(done.id, task.id);
      // The new occurrence gets the reminder.
      expect(gateway.all.single.when, DateTime(2026, 1, 11, 6));
    });

    test('undo removes the next occurrence again', () async {
      final task = await dailyTask();
      final spawnedId = await controller.complete(task);
      await controller.undoComplete(task, spawnedId);

      final open = await repository.getOpen();
      expect(open.single.id, task.id);
      expect(await repository.watchCompleted().first, isEmpty);
    });

    test('a recurring task with no date repeats from today', () async {
      final draft = await controller.draft(title: 'Stretch');
      final task = draft.copyWith(recurrence: RecurrenceType.daily);
      await controller.save(task);
      await controller.complete(task);
      expect((await repository.getOpen()).single.dueAt, DateTime(2026, 1, 11));
    });

    test('non-recurring tasks do not spawn anything', () async {
      final task = await controller.quickAdd('Once');
      expect(await controller.complete(task), isNull);
      expect(await repository.getOpen(), isEmpty);
    });
  });
}
