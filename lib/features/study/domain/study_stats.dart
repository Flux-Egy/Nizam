import '../../../core/time/day.dart';
import 'study.dart';

/// Study time totals for today, this week and per subject.
class StudyStats {
  const StudyStats({
    required this.minutesToday,
    required this.minutesThisWeek,
    required this.weekBySubject,
    required this.lastSevenDays,
    required this.streak,
  });

  final int minutesToday;

  /// Since Saturday, the start of an Egyptian week.
  final int minutesThisWeek;
  final Map<String, int> weekBySubject;

  /// Minutes per day for the last seven days, oldest first.
  final List<int> lastSevenDays;

  /// Consecutive days with some study, up to today (or yesterday).
  final int streak;

  static StudyStats from(List<StudySession> sessions, DateTime today) {
    final weekStart = startOfWeek(today);
    final perDay = <String, int>{};
    final bySubject = <String, int>{};
    var week = 0;
    for (final s in sessions) {
      perDay.update(
        dayKey(s.day),
        (m) => m + s.minutes,
        ifAbsent: () => s.minutes,
      );
      if (!s.day.isBefore(weekStart) && !s.day.isAfter(today)) {
        week += s.minutes;
        bySubject.update(
          s.subjectId,
          (m) => m + s.minutes,
          ifAbsent: () => s.minutes,
        );
      }
    }
    var cursor = perDay.containsKey(dayKey(today)) ? today : addDays(today, -1);
    var streak = 0;
    while (perDay.containsKey(dayKey(cursor))) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return StudyStats(
      minutesToday: perDay[dayKey(today)] ?? 0,
      minutesThisWeek: week,
      weekBySubject: bySubject,
      lastSevenDays: [
        for (var i = 6; i >= 0; i--) perDay[dayKey(addDays(today, -i))] ?? 0,
      ],
      streak: streak,
    );
  }
}
