import 'study.dart';

/// The two-hour window of the day in which the user studies the most.
class BestStudyTime {
  const BestStudyTime({required this.startHour, required this.share});

  /// First hour of the window (0 to 23); the window is [startHour,
  /// startHour + 2), wrapping past midnight.
  final int startHour;

  /// Fraction (0 to 1) of all studied minutes that fall in the window.
  final double share;

  int get endHour => (startHour + 2) % 24;

  /// At least this many sessions are needed before a pattern is claimed.
  static const int minSessions = 3;

  /// Minutes per hour of day over [sessions]. A session that runs past the
  /// hour is split across the hours it covers.
  static List<double> minutesByHour(List<StudySession> sessions) {
    final hours = List<double>.filled(24, 0);
    for (final s in sessions) {
      var cursor = s.startedAt;
      var left = s.minutes;
      while (left > 0) {
        final room = 60 - cursor.minute;
        final part = left < room ? left : room;
        hours[cursor.hour] += part;
        left -= part;
        cursor = cursor.add(Duration(minutes: part));
      }
    }
    return hours;
  }

  /// The best window, or null when there are too few sessions to tell.
  static BestStudyTime? from(List<StudySession> sessions) {
    if (sessions.length < minSessions) return null;
    final hours = minutesByHour(sessions);
    final total = hours.fold(0.0, (a, b) => a + b);
    if (total <= 0) return null;
    var bestStart = 0;
    var best = -1.0;
    for (var h = 0; h < 24; h++) {
      final sum = hours[h] + hours[(h + 1) % 24];
      if (sum > best) {
        best = sum;
        bestStart = h;
      }
    }
    return BestStudyTime(startHour: bestStart, share: best / total);
  }
}
