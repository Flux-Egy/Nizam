import '../../../core/time/day.dart';
import 'task.dart';

/// Works out the next due date of a recurring task.
///
/// [from] is the current due date (its time-of-day is preserved) and [today]
/// is the current day. The result is always strictly after [from] and never
/// in the past, so finishing a long-overdue daily task schedules it for
/// today/tomorrow rather than for a day that has already gone by.
///
/// Returns `null` for non-recurring tasks.
DateTime? nextOccurrence({
  required RecurrenceType recurrence,
  required DateTime from,
  required DateTime today,
  Set<int> weekdays = const {},
}) {
  if (recurrence == RecurrenceType.none) return null;

  final floor = dateOnly(today);
  var next = _step(recurrence, from, weekdays, anchorDay: from.day);

  // Catch up if the task was overdue by more than one period.
  var guard = 0;
  while (dateOnly(next).isBefore(floor) && guard < 5000) {
    next = _step(recurrence, next, weekdays, anchorDay: from.day);
    guard++;
  }
  return next;
}

DateTime _step(
  RecurrenceType recurrence,
  DateTime from,
  Set<int> weekdays, {
  required int anchorDay,
}) {
  switch (recurrence) {
    case RecurrenceType.none:
      return from;
    case RecurrenceType.daily:
      return _shiftDays(from, 1);
    case RecurrenceType.weekly:
      return _shiftDays(from, 7);
    case RecurrenceType.weekdays:
      // With no weekdays selected fall back to a plain weekly repeat.
      if (weekdays.isEmpty) return _shiftDays(from, 7);
      for (var i = 1; i <= 7; i++) {
        final candidate = _shiftDays(from, i);
        if (weekdays.contains(candidate.weekday)) return candidate;
      }
      return _shiftDays(from, 7);
    case RecurrenceType.monthly:
      // Keep the original day-of-month, clamped for shorter months
      // (e.g. the 31st becomes the 30th in April, then the 31st again in May).
      final firstOfNext = DateTime(from.year, from.month + 1, 1);
      final lastDay = DateTime(firstOfNext.year, firstOfNext.month + 1, 0).day;
      final day = anchorDay > lastDay ? lastDay : anchorDay;
      return DateTime(
        firstOfNext.year,
        firstOfNext.month,
        day,
        from.hour,
        from.minute,
      );
  }
}

/// Moves [d] by whole calendar days while keeping its time-of-day.
DateTime _shiftDays(DateTime d, int days) {
  final day = addDays(d, days);
  return DateTime(day.year, day.month, day.day, d.hour, d.minute);
}
