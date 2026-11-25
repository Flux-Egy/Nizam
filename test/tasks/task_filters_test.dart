import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/tasks/domain/task.dart';
import 'package:nizam/features/tasks/domain/task_filters.dart';

void main() {
  final today = DateTime(2026, 1, 10);
  final created = DateTime(2026, 1, 1);

  Task task(
    String id, {
    DateTime? dueAt,
    bool hasDueTime = false,
    int sortOrder = 0,
    TaskPriority priority = TaskPriority.none,
    bool urgent = false,
    bool important = false,
    DateTime? completedAt,
    DateTime? topOnDay,
    DateTime? deferredOnDay,
  }) => Task(
    id: id,
    title: id,
    createdAt: created,
    dueAt: dueAt,
    hasDueTime: hasDueTime,
    sortOrder: sortOrder,
    priority: priority,
    isUrgent: urgent,
    isImportant: important,
    completedAt: completedAt,
    topOnDay: topOnDay,
    deferredOnDay: deferredOnDay,
  );

  final open = [
    task('overdue', dueAt: DateTime(2026, 1, 8)),
    task('today', dueAt: DateTime(2026, 1, 10, 18), hasDueTime: true),
    task('tomorrow', dueAt: DateTime(2026, 1, 11)),
    task('nextWeek', dueAt: DateTime(2026, 1, 17)),
    task('someday'),
  ];

  test('today includes overdue tasks but not future or undated ones', () {
    expect(TaskFilters.today(open, today).map((t) => t.id), [
      'overdue',
      'today',
    ]);
  });

  test('upcoming lists future tasks by date, then undated ones', () {
    final shuffled = [open[4], open[3], open[2], open[1], open[0]];
    expect(TaskFilters.upcoming(shuffled, today).map((t) => t.id), [
      'tomorrow',
      'nextWeek',
      'someday',
    ]);
  });

  test('groupByDay keeps order and puts undated tasks under null', () {
    final groups = TaskFilters.groupByDay(TaskFilters.upcoming(open, today));
    expect(groups.keys, [DateTime(2026, 1, 11), DateTime(2026, 1, 17), null]);
    expect(groups[null]!.single.id, 'someday');
  });

  test('inQuadrant filters by flags and sorts by priority', () {
    final tasks = [
      task('low', urgent: true, important: true, priority: TaskPriority.low),
      task('high', urgent: true, important: true, priority: TaskPriority.high),
      task('other', important: true),
    ];
    expect(TaskFilters.inQuadrant(tasks, Quadrant.doNow).map((t) => t.id), [
      'high',
      'low',
    ]);
    expect(TaskFilters.inQuadrant(tasks, Quadrant.schedule).single.id, 'other');
    expect(TaskFilters.inQuadrant(tasks, Quadrant.later), isEmpty);
  });

  test('completedOn only returns tasks finished that day', () {
    final done = [
      task('a', completedAt: DateTime(2026, 1, 10, 8)),
      task('b', completedAt: DateTime(2026, 1, 9, 23, 59)),
    ];
    expect(TaskFilters.completedOn(done, today).single.id, 'a');
  });

  group('Task', () {
    test('a date-only task is overdue only after its day ends', () {
      final t = task('t', dueAt: DateTime(2026, 1, 10));
      expect(t.isOverdue(DateTime(2026, 1, 10, 23, 59)), isFalse);
      expect(t.isOverdue(DateTime(2026, 1, 11, 0, 1)), isTrue);
    });

    test('a timed task is overdue right after its time', () {
      final t = task('t', dueAt: DateTime(2026, 1, 10, 18), hasDueTime: true);
      expect(t.isOverdue(DateTime(2026, 1, 10, 17, 59)), isFalse);
      expect(t.isOverdue(DateTime(2026, 1, 10, 18, 1)), isTrue);
    });

    test('reminderAt counts back from the due time', () {
      final t = task(
        't',
        dueAt: DateTime(2026, 1, 10, 18),
        hasDueTime: true,
      ).copyWith(reminderMinutesBefore: 30);
      expect(t.reminderAt, DateTime(2026, 1, 10, 17, 30));
    });

    test('reminderAt of a date-only task counts back from 9 AM', () {
      final t = task(
        't',
        dueAt: DateTime(2026, 1, 10),
      ).copyWith(reminderMinutesBefore: 0);
      expect(t.reminderAt, DateTime(2026, 1, 10, 9));
    });

    test('copyWith can clear nullable fields', () {
      final t = task(
        't',
        dueAt: DateTime(2026, 1, 10),
        completedAt: DateTime(2026, 1, 10),
      ).copyWith(reminderMinutesBefore: 10);
      final cleared = t.copyWith(
        dueAt: null,
        completedAt: null,
        reminderMinutesBefore: null,
      );
      expect(cleared.dueAt, isNull);
      expect(cleared.completedAt, isNull);
      expect(cleared.reminderMinutesBefore, isNull);
      // Omitted fields are left untouched.
      expect(t.copyWith(title: 'x').dueAt, DateTime(2026, 1, 10));
    });
  });

  test('today excludes tasks deferred for today but keeps older deferrals',
      () {
    final due = DateTime(2026, 1, 10);
    final tasks = [
      task('deferredToday', dueAt: due, deferredOnDay: due),
      task('deferredYesterday',
          dueAt: due, deferredOnDay: DateTime(2026, 1, 9)),
      task('normal', dueAt: due),
    ];
    expect(TaskFilters.today(tasks, today).map((t) => t.id), [
      'deferredYesterday',
      'normal',
    ]);
  });

  test('isTopOn and isDeferredOn match only the same day', () {
    final top = task('t', topOnDay: DateTime(2026, 1, 10, 15));
    expect(isTopOn(top, today), isTrue);
    expect(isTopOn(top, DateTime(2026, 1, 11)), isFalse);
    final deferred = task('d', deferredOnDay: DateTime(2026, 1, 10, 23, 59));
    expect(isDeferredOn(deferred, today), isTrue);
    expect(isDeferredOn(deferred, DateTime(2026, 1, 9)), isFalse);
  });
}
