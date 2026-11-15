import '../../../l10n/l10n.dart';
import '../domain/exercise.dart';
import '../domain/workout.dart';

String muscleGroupLabel(AppLocalizations l10n, MuscleGroup group) =>
    switch (group) {
      MuscleGroup.chest => l10n.groupChest,
      MuscleGroup.back => l10n.groupBack,
      MuscleGroup.shoulders => l10n.groupShoulders,
      MuscleGroup.arms => l10n.groupArms,
      MuscleGroup.legs => l10n.groupLegs,
      MuscleGroup.core => l10n.groupCore,
      MuscleGroup.cardio => l10n.groupCardio,
    };

String exerciseKindLabel(AppLocalizations l10n, ExerciseKind kind) =>
    switch (kind) {
      ExerciseKind.weights => l10n.kindWeights,
      ExerciseKind.bodyweight => l10n.kindBodyweight,
      ExerciseKind.timed => l10n.kindTimed,
      ExerciseKind.cardio => l10n.kindCardio,
    };

/// A muscle name from the exercise data, in the app's language.
String muscleLabel(AppLocalizations l10n, String muscle) {
  if (l10n.localeName != 'ar') return muscle;
  return switch (muscle) {
    'chest' => 'صدر',
    'shoulders' => 'أكتاف',
    'triceps' => 'تراي',
    'biceps' => 'باي',
    'forearms' => 'ساعد',
    'lats' => 'ظهر عريض',
    'middle back' => 'منتصف الضهر',
    'lower back' => 'أسفل الضهر',
    'traps' => 'ترابيس',
    'quadriceps' => 'أمامية الفخد',
    'hamstrings' => 'خلفية الفخد',
    'glutes' => 'المؤخرة',
    'calves' => 'سمانة',
    'abdominals' => 'بطن',
    'adductors' => 'ضامّة',
    'abductors' => 'مبعّدة',
    'neck' => 'رقبة',
    _ => muscle,
  };
}

String _kg(double kg) => kg % 1 == 0 ? '${kg.toInt()}' : kg.toStringAsFixed(1);

/// "60 kg × 8", "15 reps", "1:30", "5 km · 30 min".
String setSummary(AppLocalizations l10n, ExerciseKind kind, WorkoutSet s) {
  if (s.distanceKm > 0 || kind == ExerciseKind.cardio) {
    final minutes = (s.durationSeconds / 60).round();
    return s.distanceKm > 0
        ? l10n.cardioSummary(s.distanceKm.toStringAsFixed(1), minutes)
        : l10n.minutesShort(minutes);
  }
  if (kind == ExerciseKind.timed || (s.reps == 0 && s.durationSeconds > 0)) {
    final m = s.durationSeconds ~/ 60;
    final sec = (s.durationSeconds % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }
  if (s.weightKg > 0) return l10n.setLabel(_kg(s.weightKg), s.reps);
  return l10n.repsCount(s.reps);
}
