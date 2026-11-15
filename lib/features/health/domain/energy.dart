import '../../gym/domain/exercise.dart';
import '../../gym/domain/workout.dart';

/// Sex, for the basal metabolic rate formula. Unknown uses the average of
/// the two.
enum Sex { unknown, male, female }

/// What the user wants their weight to do.
enum WeightGoal { maintain, lose, gain }

/// Energy maths: calories burned and the daily calorie target. Everything
/// is an estimate (accurate to perhaps ±15%), which is plenty for seeing
/// trends.
abstract final class Energy {
  /// Used when the user has not weighed in yet.
  static const double defaultWeightKg = 70;

  /// Calories for [minutes] of an activity at [met] for a body of
  /// [weightKg]: MET × kg × hours.
  static int burned({
    required double met,
    required double weightKg,
    required int minutes,
  }) => (met * weightKg * minutes / 60).round();

  /// Calories burned in a workout. Each exercise's MET is weighted by how
  /// much of the session it took (its sets, or its own time for cardio and
  /// holds); a session without a duration is assumed to take about two and
  /// a half minutes a set. How hard it felt nudges the result.
  static int workout(
    Workout workout, {
    required double weightKg,
    required Exercise? Function(WorkoutSet set) exerciseOf,
  }) {
    if (workout.sets.isEmpty && workout.durationMinutes == 0) return 0;
    var weightedMet = 0.0;
    var weight = 0.0;
    for (final set in workout.sets) {
      final exercise = exerciseOf(set);
      final met = exercise?.met ?? 5.0;
      // Timed and cardio sets count by their own length (in set-sized
      // units of 2.5 minutes), others count as one set each.
      final share = set.durationSeconds > 0 ? set.durationSeconds / 150 : 1.0;
      weightedMet += met * share;
      weight += share;
    }
    final met = weight == 0 ? 5.0 : weightedMet / weight;
    final minutes = workout.durationMinutes > 0
        ? workout.durationMinutes
        : (workout.sets.length * 2.5).round();
    final effort = workout.effort;
    final factor = effort == null
        ? 1.0
        : effort >= 8
        ? 1.15
        : effort <= 4
        ? 0.85
        : 1.0;
    return (burned(met: met, weightKg: weightKg, minutes: minutes) * factor)
        .round();
  }

  /// Basal metabolic rate (Mifflin–St Jeor): calories burned a day at rest.
  /// Null until height and age are known.
  static int? bmr({
    required double weightKg,
    required int heightCm,
    required int age,
    required Sex sex,
  }) {
    if (heightCm <= 0 || age <= 0) return null;
    final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
    final offset = switch (sex) {
      Sex.male => 5,
      Sex.female => -161,
      Sex.unknown => -78,
    };
    return (base + offset).round();
  }

  /// A suggested daily intake: everyday life at a light activity level
  /// (BMR × 1.375), adjusted for the goal. Exercise logged on a day is
  /// added on top of this, so it is earned back.
  static int? suggestedTarget({
    required int? bmr,
    required WeightGoal goal,
  }) {
    if (bmr == null) return null;
    final maintain = bmr * 1.375;
    return switch (goal) {
      WeightGoal.maintain => maintain,
      // About half a kilo a week either way.
      WeightGoal.lose => maintain - 500,
      WeightGoal.gain => maintain + 300,
    }.round();
  }
}
