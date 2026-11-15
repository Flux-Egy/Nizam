import '../../../core/time/day.dart';
import 'workout.dart';

/// A personal best on one exercise.
class PersonalRecord {
  const PersonalRecord({
    required this.exercise,
    required this.weightKg,
    required this.reps,
    required this.day,
  });

  final String exercise;
  final double weightKg;
  final int reps;
  final DateTime day;
}

/// Training summary: this week's sessions and the best lift per exercise.
class GymStats {
  const GymStats({
    required this.workoutsThisWeek,
    required this.volumeThisWeek,
    required this.records,
    required this.trainedToday,
  });

  final int workoutsThisWeek;
  final double volumeThisWeek;

  /// Best set (by estimated one-rep max) per exercise, strongest first.
  final List<PersonalRecord> records;
  final bool trainedToday;

  static GymStats from(List<Workout> workouts, DateTime today) {
    final weekStart = startOfWeek(today);
    var count = 0;
    var volume = 0.0;
    var trainedToday = false;
    final best = <String, (WorkoutSet, DateTime)>{};
    for (final w in workouts) {
      if (!w.day.isBefore(weekStart) && !w.day.isAfter(today)) {
        count++;
        volume += w.volume;
      }
      if (isSameDay(w.day, today)) trainedToday = true;
      for (final set in w.sets) {
        final current = best[set.exercise];
        if (set.estimatedMax > 0 &&
            (current == null || set.estimatedMax > current.$1.estimatedMax)) {
          best[set.exercise] = (set, w.day);
        }
      }
    }
    final records = [
      for (final MapEntry(key: exercise, value: (set, day)) in best.entries)
        PersonalRecord(
          exercise: exercise,
          weightKg: set.weightKg,
          reps: set.reps,
          day: day,
        ),
    ]..sort((a, b) => b.weightKg.compareTo(a.weightKg));
    return GymStats(
      workoutsThisWeek: count,
      volumeThisWeek: volume,
      records: records,
      trainedToday: trainedToday,
    );
  }
}
