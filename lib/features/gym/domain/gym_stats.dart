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
    this.caloriesThisWeek = 0,
  });

  final int workoutsThisWeek;
  final double volumeThisWeek;

  /// Best set (by estimated one-rep max) per exercise, strongest first.
  final List<PersonalRecord> records;
  final bool trainedToday;
  final int caloriesThisWeek;

  static GymStats from(List<Workout> workouts, DateTime today) {
    final weekStart = startOfWeek(today);
    var count = 0;
    var volume = 0.0;
    var trainedToday = false;
    var calories = 0;
    final best = <String, (WorkoutSet, DateTime)>{};
    // Weighted sets compete on estimated one-rep max; bodyweight sets
    // (push-ups, pull-ups) on reps, kept apart so they don't mix.
    double score(WorkoutSet s) =>
        s.weightKg > 0 ? s.estimatedMax : s.reps.toDouble();
    String key(WorkoutSet s) =>
        s.weightKg > 0 ? s.exercise : '${s.exercise}\u0000bw';
    for (final w in workouts) {
      if (!w.day.isBefore(weekStart) && !w.day.isAfter(today)) {
        count++;
        volume += w.volume;
        calories += w.calories;
      }
      if (isSameDay(w.day, today)) trainedToday = true;
      for (final set in w.sets) {
        if (set.reps <= 0) continue;
        final k = key(set);
        final current = best[k];
        if (current == null || score(set) > score(current.$1)) {
          best[k] = (set, w.day);
        }
      }
    }
    final records = [
      for (final (set, day) in best.values)
        PersonalRecord(
          exercise: set.exercise,
          weightKg: set.weightKg,
          reps: set.reps,
          day: day,
        ),
    ]..sort((a, b) {
        final byWeight = b.weightKg.compareTo(a.weightKg);
        return byWeight != 0 ? byWeight : b.reps.compareTo(a.reps);
      });
    return GymStats(
      workoutsThisWeek: count,
      volumeThisWeek: volume,
      records: records,
      trainedToday: trainedToday,
      caloriesThisWeek: calories,
    );
  }
}
