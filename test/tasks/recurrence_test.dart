import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/tasks/domain/recurrence.dart';
import 'package:nizam/features/tasks/domain/task.dart';

void main() {
  // Saturday 10 January 2026.
  final today = DateTime(2026, 1, 10);

  DateTime? next(
    RecurrenceType recurrence,
    DateTime from, {
    Set<int> weekdays = const {},
    DateTime? now,
  }) => nextOccurrence(
    recurrence: recurrence,
    from: from,
    today: now ?? today,
    weekdays: weekdays,
  );

  test('non-recurring tasks have no next occurrence', () {
    expect(next(RecurrenceType.none, today), isNull);
  });

  test('daily moves one day forward and keeps the time', () {
    expect(
      next(RecurrenceType.daily, DateTime(2026, 1, 10, 17, 30)),
      DateTime(2026, 1, 11, 17, 30),
    );
  });

  test('weekly moves seven days forward', () {
    expect(next(RecurrenceType.weekly, today), DateTime(2026, 1, 17));
  });

  test('an overdue daily task is rescheduled for today, not the past', () {
    final lastWeek = DateTime(2026, 1, 3, 8);
    expect(next(RecurrenceType.daily, lastWeek), DateTime(2026, 1, 10, 8));
  });

  test('an overdue weekly task keeps its weekday', () {
    // Due on a Wednesday three weeks ago.
    final overdue = DateTime(2025, 12, 17);
    final result = next(RecurrenceType.weekly, overdue)!;
    expect(result, DateTime(2026, 1, 14));
    expect(result.weekday, DateTime.wednesday);
  });

  group('specific weekdays', () {
    const days = {DateTime.saturday, DateTime.monday, DateTime.wednesday};

    test('jumps to the next selected day', () {
      expect(
        next(RecurrenceType.weekdays, today, weekdays: days),
        DateTime(2026, 1, 12), // Monday
      );
    });

    test('wraps around to the next week', () {
      final wednesday = DateTime(2026, 1, 14);
      expect(
        next(RecurrenceType.weekdays, wednesday, weekdays: days),
        DateTime(2026, 1, 17), // Saturday
      );
    });

    test('with a single day behaves like weekly', () {
      expect(
        next(RecurrenceType.weekdays, today, weekdays: {DateTime.saturday}),
        DateTime(2026, 1, 17),
      );
    });

    test('with no days selected falls back to weekly', () {
      expect(next(RecurrenceType.weekdays, today), DateTime(2026, 1, 17));
    });
  });

  group('monthly', () {
    test('keeps the day of the month', () {
      expect(
        next(RecurrenceType.monthly, DateTime(2026, 1, 15, 9)),
        DateTime(2026, 2, 15, 9),
      );
    });

    test('clamps to the last day of a shorter month', () {
      expect(
        next(RecurrenceType.monthly, DateTime(2026, 1, 31)),
        DateTime(2026, 2, 28),
      );
    });

    test('rolls over the year', () {
      expect(
        next(
          RecurrenceType.monthly,
          DateTime(2026, 12, 20),
          now: DateTime(2026, 12, 20),
        ),
        DateTime(2027, 1, 20),
      );
    });

    test('catching up returns to the original day after a short month', () {
      // Due 31 Jan, completed in mid-March: Feb is clamped to the 28th but
      // the next valid occurrence is 31 March again.
      expect(
        next(
          RecurrenceType.monthly,
          DateTime(2026, 1, 31),
          now: DateTime(2026, 3, 15),
        ),
        DateTime(2026, 3, 31),
      );
    });
  });
}
