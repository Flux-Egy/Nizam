/// One set of an exercise: reps at a weight (0 kg = bodyweight).
class WorkoutSet {
  const WorkoutSet({
    required this.exercise,
    required this.reps,
    this.weightKg = 0,
  });

  final String exercise;
  final int reps;
  final double weightKg;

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
  });

  final String id;
  final DateTime day;
  final String name;
  final int durationMinutes;
  final String notes;
  final List<WorkoutSet> sets;
  final DateTime createdAt;

  double get volume => sets.fold(0, (sum, s) => sum + s.volume);

  /// Exercises in the order they were first done.
  List<String> get exercises => [
    for (final s in sets) s.exercise,
  ].fold<List<String>>([], (list, e) => list.contains(e) ? list : [...list, e]);
}

/// A ready-made session to start from.
class WorkoutTemplate {
  const WorkoutTemplate(this.nameAr, this.nameEn, this.exercises);

  final String nameAr;
  final String nameEn;
  final List<String> exercises;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

const List<WorkoutTemplate> workoutTemplates = [
  WorkoutTemplate('Push (صدر وكتف وتراي)', 'Push', [
    'Bench press',
    'Overhead press',
    'Incline dumbbell press',
    'Lateral raise',
    'Triceps pushdown',
  ]),
  WorkoutTemplate('Pull (ضهر وباي)', 'Pull', [
    'Deadlift',
    'Pull-up',
    'Barbell row',
    'Face pull',
    'Biceps curl',
  ]),
  WorkoutTemplate('Legs (رجل)', 'Legs', [
    'Squat',
    'Romanian deadlift',
    'Leg press',
    'Leg curl',
    'Calf raise',
  ]),
  WorkoutTemplate('Full body (الجسم كله)', 'Full body', [
    'Squat',
    'Bench press',
    'Barbell row',
    'Overhead press',
    'Plank',
  ]),
  WorkoutTemplate('في البيت من غير أدوات', 'Home, no equipment', [
    'Push-up',
    'Bodyweight squat',
    'Lunge',
    'Plank',
    'Burpee',
  ]),
];
