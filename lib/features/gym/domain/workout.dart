/// One set of an exercise: reps at a weight (0 kg = bodyweight).
class WorkoutSet {
  const WorkoutSet({
    required this.exercise,
    this.reps = 0,
    this.weightKg = 0,
    this.durationSeconds = 0,
    this.distanceKm = 0,
    this.exerciseId,
  });

  /// The exercise's name as the user sees it.
  final String exercise;
  final int reps;

  /// Extra weight; 0 = bodyweight only.
  final double weightKg;

  /// Time held (plank) or spent (cardio).
  final int durationSeconds;

  /// Distance covered, for cardio.
  final double distanceKm;

  /// The library exercise this set is of, if picked from the library.
  final String? exerciseId;

  /// Estimated one-rep max (Epley), used for personal records.
  double get estimatedMax =>
      weightKg <= 0 ? 0 : weightKg * (1 + reps / 30);

  /// Weight × reps, the usual measure of training volume.
  double get volume => weightKg * reps;
}

/// A training session.
class Workout {
  const Workout({
    required this.id,
    required this.day,
    required this.name,
    required this.createdAt,
    this.durationMinutes = 0,
    this.notes = '',
    this.sets = const [],
    this.effort,
    this.calories = 0,
  });

  final String id;
  final DateTime day;
  final String name;
  final int durationMinutes;
  final String notes;
  final List<WorkoutSet> sets;
  final DateTime createdAt;

  /// How hard it felt, 1 (easy) to 10 (all out); null if not rated.
  final int? effort;

  /// Estimated calories burned, worked out when the workout is saved.
  final int calories;

  /// Total reps across bodyweight and weighted sets.
  int get totalReps => sets.fold(0, (sum, s) => sum + s.reps);

  double get volume => sets.fold(0, (sum, s) => sum + s.volume);

  /// Exercises in the order they were first done.
  List<String> get exercises => [
    for (final s in sets) s.exercise,
  ].fold<List<String>>([], (list, e) => list.contains(e) ? list : [...list, e]);
}

/// A ready-made session to start from: library exercise ids.
class WorkoutTemplate {
  const WorkoutTemplate(this.nameAr, this.nameEn, this.exerciseIds);

  final String nameAr;
  final String nameEn;
  final List<String> exerciseIds;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

const List<WorkoutTemplate> workoutTemplates = [
  WorkoutTemplate('Push (صدر وكتف وتراي)', 'Push', [
    'Barbell_Bench_Press_-_Medium_Grip',
    'Standing_Military_Press',
    'Incline_Dumbbell_Press',
    'Side_Lateral_Raise',
    'Triceps_Pushdown',
  ]),
  WorkoutTemplate('Pull (ضهر وباي)', 'Pull', [
    'Barbell_Deadlift',
    'Pullups',
    'Bent_Over_Barbell_Row',
    'Face_Pull',
    'Barbell_Curl',
  ]),
  WorkoutTemplate('Legs (رجل)', 'Legs', [
    'Barbell_Squat',
    'Romanian_Deadlift',
    'Leg_Press',
    'Lying_Leg_Curls',
    'Standing_Calf_Raises',
  ]),
  WorkoutTemplate('Full body (الجسم كله)', 'Full body', [
    'Barbell_Squat',
    'Barbell_Bench_Press_-_Medium_Grip',
    'Bent_Over_Barbell_Row',
    'Standing_Military_Press',
    'Plank',
  ]),
  WorkoutTemplate('كاليسثنكس (عقلة وضغط ومتوازي)', 'Calisthenics', [
    'Pullups',
    'Pushups',
    'Dips_-_Triceps_Version',
    'Chin-Up',
    'Hanging_Leg_Raise',
  ]),
  WorkoutTemplate('في البيت من غير أدوات', 'Home, no equipment', [
    'Pushups',
    'Bodyweight_Squat',
    'Bodyweight_Walking_Lunge',
    'Plank',
    'Mountain_Climbers',
  ]),
  WorkoutTemplate('كارديو', 'Cardio', ['Running_Treadmill', 'Rope_Jumping']),
];
