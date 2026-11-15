import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/workout.dart';

/// Workouts and their sets in the local database.
class GymRepository {
  GymRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  /// Every workout, newest first, with its sets.
  ///
  /// Saving a workout always rewrites its row, so watching the workouts
  /// table alone is enough to notice set changes too.
  Stream<List<Workout>> watchWorkouts() {
    final query = _db.select(_db.workouts)
      ..where((w) => w.deletedAt.isNull())
      ..orderBy([
        (w) => OrderingTerm.desc(w.day),
        (w) => OrderingTerm.desc(w.createdAt),
      ]);
    return query.watch().asyncMap((rows) async {
      if (rows.isEmpty) return const <Workout>[];
      final ids = [for (final r in rows) r.id];
      final setRows =
          await (_db.select(_db.workoutSets)
                ..where((s) => s.deletedAt.isNull() & s.workoutId.isIn(ids))
                ..orderBy([(s) => OrderingTerm.asc(s.sortOrder)]))
              .get();
      final byWorkout = <String, List<WorkoutSet>>{};
      for (final s in setRows) {
        byWorkout
            .putIfAbsent(s.workoutId, () => [])
            .add(
              WorkoutSet(
                exercise: s.exercise,
                reps: s.reps,
                weightKg: s.weightKg,
                durationSeconds: s.durationSeconds,
                distanceKm: s.distanceKm,
                exerciseId: s.exerciseId,
              ),
            );
      }
      return [
        for (final r in rows)
          Workout(
            id: r.id,
            day: parseDayKey(r.day),
            name: r.name,
            durationMinutes: r.durationMinutes,
            notes: r.notes,
            sets: byWorkout[r.id] ?? const [],
            createdAt: r.createdAt.toLocal(),
            effort: r.effort,
            calories: r.calories,
          ),
      ];
    });
  }

  Future<void> save(Workout workout) async {
    final now = _now();
    await _db.transaction(() async {
      // The sets reference a workout row that is written below, so check
      // foreign keys at the end of the transaction instead of per insert.
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');
      // Sets first, so the workout row (which the stream watches) changes
      // last and the new sets are already there when it is re-read.
      for (final (index, set) in workout.sets.indexed) {
        final row = WorkoutSetsCompanion(
          id: Value('${workout.id}_$index'),
          createdAt: Value(now),
          updatedAt: Value(now),
          deletedAt: const Value(null),
          isDirty: const Value(true),
          workoutId: Value(workout.id),
          exercise: Value(set.exercise),
          reps: Value(set.reps),
          weightKg: Value(set.weightKg),
          sortOrder: Value(index),
          durationSeconds: Value(set.durationSeconds),
          distanceKm: Value(set.distanceKm),
          exerciseId: Value(set.exerciseId),
        );
        await _db
            .into(_db.workoutSets)
            .insert(
              row,
              onConflict: DoUpdate(
                (_) => row.copyWith(createdAt: const Value.absent()),
              ),
            );
      }
      // Sets beyond the new count were removed in the editor.
      await (_db.update(_db.workoutSets)..where(
            (s) =>
                s.workoutId.equals(workout.id) &
                s.sortOrder.isBiggerOrEqualValue(workout.sets.length) &
                s.deletedAt.isNull(),
          ))
          .write(
            WorkoutSetsCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
              isDirty: const Value(true),
            ),
          );

      final row = WorkoutsCompanion(
        id: Value(workout.id),
        createdAt: Value(workout.createdAt.toUtc()),
        updatedAt: Value(now),
        isDirty: const Value(true),
        day: Value(dayKey(workout.day)),
        name: Value(workout.name),
        durationMinutes: Value(workout.durationMinutes),
        notes: Value(workout.notes),
        effort: Value(workout.effort),
        calories: Value(workout.calories),
      );
      await _db
          .into(_db.workouts)
          .insert(
            row,
            onConflict: DoUpdate(
              (_) => row.copyWith(createdAt: const Value.absent()),
            ),
          );
    });
  }

  Future<void> delete(String id) async {
    final now = _now();
    await _db.transaction(() async {
      await (_db.update(_db.workoutSets)..where((s) => s.workoutId.equals(id)))
          .write(
            WorkoutSetsCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
              isDirty: const Value(true),
            ),
          );
      await (_db.update(_db.workouts)..where((w) => w.id.equals(id))).write(
        WorkoutsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
    });
  }
}
