/// How an exercise is measured.
enum ExerciseKind {
  /// Weight × reps (bench press, squat…).
  weights,

  /// Reps of your own body weight (push-ups, pull-ups…); extra weight is
  /// optional.
  bodyweight,

  /// Held for time (plank).
  timed,

  /// Minutes and distance (running, cycling).
  cardio,
}

/// The muscle groups the library is browsed by.
enum MuscleGroup { chest, back, shoulders, arms, legs, core, cardio }

/// One exercise from the bundled library, with two photos (start and end
/// position).
class Exercise {
  const Exercise({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.kind,
    required this.group,
    required this.met,
    required this.level,
    required this.equipment,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.tipAr,
    required this.instructionsEn,
  });

  final String id;
  final String nameEn;
  final String nameAr;
  final ExerciseKind kind;
  final MuscleGroup group;

  /// Metabolic equivalent: energy use relative to sitting still, used to
  /// estimate calories burned.
  final double met;
  final String level;
  final String equipment;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String tipAr;
  final List<String> instructionsEn;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// The start (0) and end (1) position photos.
  String image(int frame) => 'assets/exercises/${id}_$frame.jpg';
}
