import '../../../core/time/day.dart';

/// The seven-day summary shown on the weekly review screen, built from the
/// life score and mood of each day.
class WeeklyReview {
  const WeeklyReview({
    required this.days,
    required this.scores,
    required this.moods,
    required this.previousAverageScore,
  });

  /// The seven days, oldest first, ending today.
  final List<DateTime> days;

  /// Life score per day (0 when nothing was logged).
  final List<int> scores;

  /// Mood (1 to 5) per day, null when not logged.
  final List<int?> moods;

  /// Average life score of the seven days before, or null without data.
  final int? previousAverageScore;

  factory WeeklyReview.build({
    required DateTime today,
    required Map<String, int> scores,
    required Map<String, int> moods,
  }) {
    final days = [for (var i = 6; i >= 0; i--) addDays(today, -i)];
    final before = [for (var i = 13; i >= 7; i--) addDays(today, -i)];
    final previous = [
      for (final d in before)
        if ((scores[dayKey(d)] ?? 0) > 0) scores[dayKey(d)]!,
    ];
    return WeeklyReview(
      days: days,
      scores: [for (final d in days) scores[dayKey(d)] ?? 0],
      moods: [for (final d in days) moods[dayKey(d)]],
      previousAverageScore: previous.isEmpty
          ? null
          : previous.reduce((a, b) => a + b) ~/ previous.length,
    );
  }

  List<int> get _scored => [
    for (final s in scores)
      if (s > 0) s,
  ];

  /// Average life score over the days that have one.
  int? get averageScore =>
      _scored.isEmpty ? null : _scored.reduce((a, b) => a + b) ~/ _scored.length;

  /// Change against the week before, or null when either has no data.
  int? get scoreChange {
    final now = averageScore;
    final before = previousAverageScore;
    return now == null || before == null ? null : now - before;
  }

  /// Index in [days] of the best day, or null when no day has a score.
  int? get bestDayIndex {
    int? best;
    for (var i = 0; i < scores.length; i++) {
      if (scores[i] > 0 && (best == null || scores[i] > scores[best])) best = i;
    }
    return best;
  }

  /// Average mood over the days that have one.
  double? get averageMood {
    final values = [...moods.nonNulls];
    return values.isEmpty
        ? null
        : values.reduce((a, b) => a + b) / values.length;
  }

  /// Days with any logged score.
  int get activeDays => _scored.length;
}

/// One cell of the yearly mood heatmap.
class MoodCell {
  const MoodCell(this.day, this.mood);
  final DateTime day;

  /// 1 to 5, or null when nothing was logged that day.
  final int? mood;
}

/// Mood cells for every day of [month] in [year], in order.
List<MoodCell> moodMonth(int year, int month, Map<String, int> moods) {
  final length = DateTime(year, month + 1, 0).day;
  return [
    for (var d = 1; d <= length; d++)
      MoodCell(DateTime(year, month, d), moods[dayKey(DateTime(year, month, d))]),
  ];
}
