import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/gym/data/gym_repository.dart';
import 'package:nizam/features/gym/domain/gym_stats.dart';
import 'package:nizam/features/gym/domain/workout.dart';

import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 18);
  final today = DateTime(2026, 1, 14);

  Workout workout(String id, DateTime day, List<WorkoutSet> sets) => Workout(
    id: id,
    day: day,
    name: 'Push',
    createdAt: day,
    sets: sets,
  );

  test('stats: week count, volume and personal records', () {
    final stats = GymStats.from([
      workout('a', today, const [
        WorkoutSet(exercise: 'Bench press', reps: 5, weightKg: 80),
        WorkoutSet(exercise: 'Bench press', reps: 10, weightKg: 60),
      ]),
      workout('b', DateTime(2026, 1, 5), const [
        WorkoutSet(exercise: 'Squat', reps: 5, weightKg: 100),
      ]),
    ], today);
    expect(stats.workoutsThisWeek, 1);
    expect(stats.volumeThisWeek, 5 * 80 + 10 * 60);
    expect(stats.trainedToday, isTrue);
    expect(stats.records.first.exercise, 'Squat');
    final bench = stats.records.singleWhere((r) => r.exercise == 'Bench press');
    // 80×5 (≈93 kg 1RM) beats 60×10 (80 kg).
    expect((bench.weightKg, bench.reps), (80.0, 5));
  });

  test('exercises are listed once each, in order', () {
    final w = workout('a', today, const [
      WorkoutSet(exercise: 'A', reps: 5),
      WorkoutSet(exercise: 'B', reps: 5),
      WorkoutSet(exercise: 'A', reps: 5),
    ]);
    expect(w.exercises, ['A', 'B']);
  });

  group('GymRepository', () {
    late AppDatabase db;
    late GymRepository repo;
    setUp(() {
      db = createTestDatabase();
      repo = GymRepository(db, clock: () => now);
    });
    tearDown(() => db.close());

    test('saves sets, edits remove extra sets, delete hides it', () async {
      await repo.save(
        workout('w', today, const [
          WorkoutSet(exercise: 'Squat', reps: 5, weightKg: 100),
          WorkoutSet(exercise: 'Squat', reps: 5, weightKg: 100),
          WorkoutSet(exercise: 'Lunge', reps: 10),
        ]),
      );
      var loaded = (await repo.watchWorkouts().first).single;
      expect(loaded.sets, hasLength(3));
      expect(loaded.sets.first.weightKg, 100);

      await repo.save(
        workout('w', today, const [
          WorkoutSet(exercise: 'Squat', reps: 3, weightKg: 110),
        ]),
      );
      loaded = (await repo.watchWorkouts().first).single;
      expect(loaded.sets.single.reps, 3);

      await repo.delete('w');
      expect(await repo.watchWorkouts().first, isEmpty);
    });
  });
}
