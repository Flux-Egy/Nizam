import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/gym_repository.dart';
import '../domain/gym_stats.dart';
import '../domain/workout.dart';

final gymRepositoryProvider = Provider<GymRepository>(
  (ref) => GymRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Every workout, newest first.
final workoutsProvider = StreamProvider<List<Workout>>(
  (ref) => ref.watch(gymRepositoryProvider).watchWorkouts(),
);

final gymStatsProvider = Provider<GymStats>((ref) {
  final workouts = ref.watch(workoutsProvider).value ?? const [];
  return GymStats.from(workouts, ref.watch(todayProvider));
});
