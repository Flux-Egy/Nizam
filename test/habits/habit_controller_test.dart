import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/notifications/notification_gateway.dart';
import 'package:nizam/features/habits/data/drift_habit_repository.dart';
import 'package:nizam/features/habits/data/habit_reminder_scheduler.dart';
import 'package:nizam/features/habits/domain/habit.dart';
import 'package:nizam/features/habits/presentation/habit_controller.dart';
import 'package:nizam/l10n/app_localizations.dart';

import '../support/fake_notification_gateway.dart';
import '../support/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftHabitRepository repository;
  late FakeNotificationGateway gateway;
  late HabitController controller;
  late bool remindersEnabled;
  final now = DateTime(2026, 1, 14, 9);

  setUp(() {
    db = createTestDatabase();
    repository = DriftHabitRepository(db, clock: () => now);
    gateway = FakeNotificationGateway();
    remindersEnabled = true;
    controller = HabitController(
      repository,
      HabitReminderScheduler(
        gateway,
        isEnabled: () => remindersEnabled,
        l10n: () => lookupAppLocalizations(const Locale('en')),
      ),
      () => now,
    );
  });

  tearDown(() => db.close());

  Future<Habit> create({
    HabitFrequency frequency = HabitFrequency.daily,
    Set<int> weekdays = const {},
    int? reminderMinutes = 21 * 60,
  }) async {
    final habit = (await controller.draft()).copyWith(
      name: 'Read 10 pages',
      frequency: frequency,
      weekdays: weekdays,
      reminderMinutes: reminderMinutes,
    );
    await controller.save(habit);
    return habit;
  }

  test('draft starts today and goes to the end of the list', () async {
    await create();
    final draft = await controller.draft();
    expect(draft.startDay, DateTime(2026, 1, 14));
    expect(draft.sortOrder, 1);
  });

  test('toggle flips the log for a day', () async {
    final habit = await create();
    expect(await controller.toggle(habit, now, logged: false), isTrue);
    expect(
      (await repository.watchLogs().first).isLogged(habit.id, now),
      isTrue,
    );

    expect(await controller.toggle(habit, now, logged: true), isFalse);
    expect(
      (await repository.watchLogs().first).isLogged(habit.id, now),
      isFalse,
    );
  });

  group('reminders', () {
    test('a daily habit gets one repeating daily notification', () async {
      await create();
      final notification = gateway.all.single;
      expect(notification.channel, NotificationChannel.habits);
      expect(notification.title, 'Read 10 pages');
      expect(notification.minutesOfDay, 21 * 60);
      expect(notification.weekday, isNull);
      expect(notification.payload, '/habits');
    });

    test('a specific-days habit gets one notification per weekday', () async {
      await create(
        frequency: HabitFrequency.specificDays,
        weekdays: {DateTime.saturday, DateTime.monday, DateTime.wednesday},
      );
      expect(gateway.all.map((n) => n.weekday).toSet(), {
        DateTime.saturday,
        DateTime.monday,
        DateTime.wednesday,
      });
    });

    test('changing the schedule replaces the old notifications', () async {
      final habit = await create(
        frequency: HabitFrequency.specificDays,
        weekdays: {DateTime.saturday, DateTime.monday},
      );
      await controller.save(habit.copyWith(frequency: HabitFrequency.daily));
      expect(gateway.all.single.weekday, isNull);

      await controller.save(habit.copyWith(reminderMinutes: null));
      expect(gateway.all, isEmpty);
    });

    test('archiving and deleting cancel the reminder', () async {
      final habit = await create();
      await controller.setArchived(habit, true);
      expect(gateway.all, isEmpty);

      await controller.setArchived(habit, false);
      expect(gateway.all, hasLength(1));

      await controller.delete(habit);
      expect(gateway.all, isEmpty);
    });

    test(
      'nothing is scheduled while habit reminders are switched off',
      () async {
        remindersEnabled = false;
        await create();
        expect(gateway.all, isEmpty);

        remindersEnabled = true;
        await controller.resyncReminders();
        expect(gateway.all, hasLength(1));
      },
    );
  });

  test('notification ids are stable and distinct', () {
    expect(stableNotificationId('task:abc'), stableNotificationId('task:abc'));
    expect(
      stableNotificationId('task:abc'),
      isNot(stableNotificationId('task:abd')),
    );
    expect(stableNotificationId('habit:x:0'), inInclusiveRange(0, 0x7fffffff));
  });
}
