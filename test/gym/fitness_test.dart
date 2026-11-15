import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/gym/data/exercise_library.dart';
import 'package:nizam/features/gym/domain/exercise.dart';
import 'package:nizam/features/gym/domain/gym_stats.dart';
import 'package:nizam/features/gym/domain/workout.dart';
import 'package:nizam/features/health/domain/energy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('exercise library', () {
    test('has unique ids, both photos, and Arabic names', () async {
      expect(exerciseLibrary.length, greaterThanOrEqualTo(50));
      expect(exerciseLibrary.map((e) => e.id).toSet(), hasLength(exerciseLibrary.length));
      for (final e in exerciseLibrary) {
        expect(e.nameAr, isNotEmpty);
        expect(e.tipAr, isNotEmpty);
        expect(e.met, greaterThan(0));
        for (final frame in [0, 1]) {
          final bytes = await rootBundle.load(e.image(frame));
          expect(bytes.lengthInBytes, greaterThan(1000), reason: e.image(frame));
        }
      }
    });

    test('push-ups and pull-ups are bodyweight; plank is timed', () {
      expect(findExercise(id: 'Pushups')!.kind, ExerciseKind.bodyweight);
      expect(findExercise(id: 'Pullups')!.kind, ExerciseKind.bodyweight);
      expect(findExercise(id: 'Plank')!.kind, ExerciseKind.timed);
      expect(findExercise(id: 'Running_Treadmill')!.kind, ExerciseKind.cardio);
    });

    test('finds exercises by id or by name in either language', () {
      expect(findExercise(name: 'ضغط')?.id, 'Pushups');
      expect(findExercise(name: 'pullups')?.id, 'Pullups');
      expect(findExercise(name: 'Something else'), isNull);
    });

    test('every template uses library exercises', () {
      for (final t in workoutTemplates) {
        for (final id in t.exerciseIds) {
          expect(findExercise(id: id), isNotNull, reason: '${t.nameEn}: $id');
        }
      }
    });
  });

  group('energy', () {
    test('calories burned = MET × kg × hours', () {
      // Running (9.8 MET) for 30 minutes at 70 kg ≈ 343 kcal.
      expect(Energy.burned(met: 9.8, weightKg: 70, minutes: 30), 343);
    });

    test('workout calories follow duration, exercises and effort', () {
      Workout w({int? effort}) => Workout(
        id: 'w',
        day: DateTime(2026, 1, 14),
        name: 'Calisthenics',
        createdAt: DateTime(2026, 1, 14),
        durationMinutes: 40,
        effort: effort,
        sets: const [
          WorkoutSet(exercise: 'Pull-ups', exerciseId: 'Pullups', reps: 8),
          WorkoutSet(exercise: 'Push-ups', exerciseId: 'Pushups', reps: 20),
        ],
      );
      int kcal(Workout workout) => Energy.workout(
        workout,
        weightKg: 70,
        exerciseOf: (s) => findExercise(id: s.exerciseId, name: s.exercise),
      );
      // 8 MET × 70 kg × 40 min = 373 kcal.
      expect(kcal(w()), 373);
      expect(kcal(w(effort: 9)), greaterThan(kcal(w())));
      expect(kcal(w(effort: 3)), lessThan(kcal(w())));
    });

    test('BMR (Mifflin–St Jeor) and the suggested target', () {
      final bmr = Energy.bmr(weightKg: 70, heightCm: 175, age: 20, sex: Sex.male);
      // 10×70 + 6.25×175 − 5×20 + 5 = 1698.75.
      expect(bmr, 1699);
      expect(Energy.bmr(weightKg: 70, heightCm: 0, age: 20, sex: Sex.male), isNull);
      expect(
        Energy.suggestedTarget(bmr: 1699, goal: WeightGoal.lose),
        (1699 * 1.375 - 500).round(),
      );
    });
  });

  test('bodyweight records are counted in reps', () {
    final stats = GymStats.from([
      Workout(
        id: 'a',
        day: DateTime(2026, 1, 14),
        name: 'Calisthenics',
        createdAt: DateTime(2026, 1, 14),
        sets: const [
          WorkoutSet(exercise: 'Pull-ups', reps: 8),
          WorkoutSet(exercise: 'Pull-ups', reps: 12),
          WorkoutSet(exercise: 'Bench press', reps: 5, weightKg: 80),
        ],
      ),
    ], DateTime(2026, 1, 14));
    final pullups = stats.records.singleWhere((r) => r.exercise == 'Pull-ups');
    expect((pullups.weightKg, pullups.reps), (0.0, 12));
  });
}
