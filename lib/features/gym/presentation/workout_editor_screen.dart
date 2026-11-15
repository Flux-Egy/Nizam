import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../../health/domain/energy.dart';
import '../../health/presentation/health_providers.dart';
import '../data/exercise_library.dart';
import '../domain/exercise.dart';
import '../domain/workout.dart';
import 'exercise_library_screen.dart';
import 'gym_labels.dart';
import 'gym_providers.dart';

/// Logs a new workout ([workoutId] = 'new') or edits an existing one.
///
/// Each set asks only for what its exercise is measured in: weight and
/// reps, reps (with optional extra weight) for push-ups and pull-ups,
/// seconds for a plank, minutes and kilometres for cardio. Calories burned
/// are estimated as you go.
class WorkoutEditorScreen extends ConsumerStatefulWidget {
  const WorkoutEditorScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  ConsumerState<WorkoutEditorScreen> createState() =>
      _WorkoutEditorScreenState();
}

/// An editable set.
class _SetDraft {
  _SetDraft(
    String exercise, {
    this.exerciseId,
    this.reps = 10,
    this.weight = 0,
    this.seconds = 0,
    this.distance = 0,
  }) : exercise = TextEditingController(text: exercise);

  final TextEditingController exercise;
  String? exerciseId;
  int reps;
  double weight;
  int seconds;
  double distance;

  Exercise? get libraryExercise =>
      findExercise(id: exerciseId, name: exercise.text);

  ExerciseKind get kind => libraryExercise?.kind ?? ExerciseKind.weights;

  WorkoutSet toSet() => WorkoutSet(
    exercise: exercise.text.trim(),
    exerciseId: exerciseId ?? libraryExercise?.id,
    reps: kind == ExerciseKind.timed || kind == ExerciseKind.cardio ? 0 : reps,
    weightKg: kind == ExerciseKind.cardio || kind == ExerciseKind.timed
        ? 0
        : weight,
    durationSeconds: kind == ExerciseKind.timed || kind == ExerciseKind.cardio
        ? seconds
        : 0,
    distanceKm: kind == ExerciseKind.cardio ? distance : 0,
  );

  bool get isFilled => switch (kind) {
    ExerciseKind.timed || ExerciseKind.cardio => seconds > 0,
    _ => reps > 0,
  };
}

class _WorkoutEditorScreenState extends ConsumerState<WorkoutEditorScreen> {
  final TextEditingController _name = TextEditingController();
  final List<_SetDraft> _sets = [];
  int _duration = 60;
  int? _effort;
  Workout? _existing;
  bool _loaded = false;

  bool get _isNew => widget.workoutId == 'new';

  @override
  void dispose() {
    _name.dispose();
    for (final s in _sets) {
      s.exercise.dispose();
    }
    super.dispose();
  }

  void _load(List<Workout> workouts) {
    if (_loaded) return;
    _loaded = true;
    final existing = workouts.where((w) => w.id == widget.workoutId).firstOrNull;
    _existing = existing;
    if (existing == null) return;
    _name.text = existing.name;
    _duration = existing.durationMinutes;
    _effort = existing.effort;
    for (final s in existing.sets) {
      _sets.add(
        _SetDraft(
          s.exercise,
          exerciseId: s.exerciseId,
          reps: s.reps,
          weight: s.weightKg,
          seconds: s.durationSeconds,
          distance: s.distanceKm,
        ),
      );
    }
  }

  /// New sets for [exercise]: three for strength work, one for holds and
  /// cardio, pre-filled with sensible starting values.
  List<_SetDraft> _setsFor(Exercise exercise) {
    final name = exercise.name(context.languageCode);
    return switch (exercise.kind) {
      ExerciseKind.cardio => [
        _SetDraft(name, exerciseId: exercise.id, seconds: 20 * 60),
      ],
      ExerciseKind.timed => [
        for (var i = 0; i < 3; i++)
          _SetDraft(name, exerciseId: exercise.id, seconds: 30),
      ],
      _ => [
        for (var i = 0; i < 3; i++) _SetDraft(name, exerciseId: exercise.id),
      ],
    };
  }

  void _applyTemplate(WorkoutTemplate template) {
    setState(() {
      _name.text = template.name(context.languageCode);
      for (final s in _sets) {
        s.exercise.dispose();
      }
      _sets
        ..clear()
        ..addAll([
          for (final id in template.exerciseIds)
            if (findExercise(id: id) case final e?) ..._setsFor(e),
        ]);
    });
  }

  Future<void> _addFromLibrary() async {
    final exercise = await pickExercise(context);
    if (exercise == null || !mounted) return;
    setState(() => _sets.addAll(_setsFor(exercise)));
  }

  Workout _build() {
    final now = ref.read(clockProvider)();
    final existing = _existing;
    final draft = Workout(
      id: existing?.id ?? newId(),
      day: existing?.day ?? dateOnly(now),
      name: _name.text.trim(),
      durationMinutes: _duration,
      createdAt: existing?.createdAt ?? now,
      effort: _effort,
      sets: [
        for (final s in _sets)
          if (s.exercise.text.trim().isNotEmpty && s.isFilled) s.toSet(),
      ],
    );
    final calories = Energy.workout(
      draft,
      weightKg: ref.read(currentWeightProvider),
      exerciseOf: (set) => findExercise(id: set.exerciseId, name: set.exercise),
    );
    return Workout(
      id: draft.id,
      day: draft.day,
      name: draft.name,
      durationMinutes: draft.durationMinutes,
      createdAt: draft.createdAt,
      effort: draft.effort,
      sets: draft.sets,
      calories: calories,
    );
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await ref.read(gymRepositoryProvider).save(_build());
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final workouts = ref.watch(workoutsProvider);
    if (!_isNew && !workouts.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _load(workouts.value ?? const []);
    final language = context.languageCode;
    ref.watch(currentWeightProvider);
    final calories = _build().calories;

    // The best set of each exercise in the most recent other workout that
    // had it: the number to beat this time (progressive overload).
    final lastTime = <String, WorkoutSet>{};
    for (final w in workouts.value ?? const <Workout>[]) {
      if (w.id == widget.workoutId) continue;
      final bestHere = <String, WorkoutSet>{};
      for (final set in w.sets) {
        final key =
            findExercise(id: set.exerciseId, name: set.exercise)?.id ??
            set.exercise.toLowerCase();
        final best = bestHere[key];
        if (best == null || setScore(set) > setScore(best)) {
          bestHere[key] = set;
        }
      }
      for (final MapEntry(:key, :value) in bestHere.entries) {
        lastTime.putIfAbsent(key, () => value);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.newWorkout : l10n.editWorkout),
        actions: [
          if (_existing != null)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final navigator = Navigator.of(context);
                await ref.read(gymRepositoryProvider).delete(_existing!.id);
                navigator.pop();
              },
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.local_fire_department_rounded, color: scheme.error),
              const SizedBox(width: 4),
              Text(
                l10n.kcalBurned(calories),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _name.text.trim().isEmpty ? null : _save,
                  child: Text(l10n.save),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        // Room at the end so the last set can scroll clear of the save bar.
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(hintText: l10n.workoutNameHint),
            onChanged: (_) => setState(() {}),
          ),
          if (_isNew && _sets.isEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.templates, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in workoutTemplates)
                  ActionChip(
                    label: Text(t.name(language)),
                    onPressed: () => _applyTemplate(t),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          NumberStepper(
            label: l10n.durationLabel,
            value: _duration,
            step: 5,
            max: 300,
            format: l10n.minutesShort,
            onChanged: (v) => setState(() => _duration = v),
          ),
          const SizedBox(height: 8),
          Text(
            _effort == null
                ? l10n.effortHint
                : l10n.effortValue(_effort!),
            style: theme.textTheme.bodyLarge,
          ),
          Slider(
            value: (_effort ?? 6).toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: '${_effort ?? 6}',
            onChanged: (v) => setState(() => _effort = v.round()),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _addFromLibrary,
                  icon: const Icon(Icons.fitness_center_rounded),
                  label: Text(l10n.addExercise),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() {
                    final last = _sets.lastOrNull;
                    _sets.add(
                      _SetDraft(
                        last?.exercise.text ?? '',
                        exerciseId: last?.exerciseId,
                        reps: last?.reps ?? 10,
                        weight: last?.weight ?? 0,
                        seconds: last?.seconds ?? 0,
                        distance: last?.distance ?? 0,
                      ),
                    );
                  }),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.addSet),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (index, set) in _sets.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SetCard(
                key: ObjectKey(set),
                set: set,
                number: index + 1,
                lastTime: lastTime[set.libraryExercise?.id ??
                    set.exercise.text.trim().toLowerCase()],
                onChanged: () => setState(() {}),
                onRemove: () => setState(() {
                  _sets.removeAt(index).exercise.dispose();
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _SetCard extends StatelessWidget {
  const _SetCard({
    super.key,
    required this.set,
    required this.number,
    required this.lastTime,
    required this.onChanged,
    required this.onRemove,
  });

  final _SetDraft set;
  final int number;
  final WorkoutSet? lastTime;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final exercise = set.libraryExercise;
    final kind = set.kind;
    String half(int v) => v.isEven ? '${v ~/ 2}' : '${v / 2}';

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      child: Column(
        children: [
          Row(
            children: [
              if (exercise != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      exercise.image(0),
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      cacheWidth: 96,
                    ),
                  ),
                ),
              Expanded(
                child: TextField(
                  controller: set.exercise,
                  onChanged: (_) {
                    set.exerciseId = null;
                    onChanged();
                  },
                  decoration: InputDecoration(
                    hintText: l10n.exerciseHint,
                    isDense: true,
                    prefixText: '$number. ',
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.delete,
                icon: const Icon(Icons.close_rounded),
                onPressed: onRemove,
              ),
            ],
          ),
          if (lastTime case final last?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.lastTimeBeat(setSummary(l10n, kind, last)),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
          ...switch (kind) {
            ExerciseKind.cardio => [
              NumberStepper(
                label: l10n.durationLabel,
                value: set.seconds ~/ 60,
                min: 1,
                max: 300,
                format: l10n.minutesShort,
                onChanged: (v) {
                  set.seconds = v * 60;
                  onChanged();
                },
              ),
              NumberStepper(
                label: l10n.distanceKm,
                value: (set.distance * 2).round(),
                max: 400,
                format: half,
                onChanged: (v) {
                  set.distance = v / 2;
                  onChanged();
                },
              ),
            ],
            ExerciseKind.timed => [
              NumberStepper(
                label: l10n.holdSeconds,
                value: set.seconds,
                step: 5,
                min: 5,
                max: 1200,
                onChanged: (v) {
                  set.seconds = v;
                  onChanged();
                },
              ),
            ],
            ExerciseKind.bodyweight || ExerciseKind.weights => [
              NumberStepper(
                label: l10n.reps,
                value: set.reps,
                min: 1,
                max: 200,
                onChanged: (v) {
                  set.reps = v;
                  onChanged();
                },
              ),
              NumberStepper(
                label: kind == ExerciseKind.bodyweight
                    ? l10n.extraWeightKg
                    : l10n.weightKg,
                value: (set.weight * 2).round(),
                step: 5,
                max: 1000,
                format: half,
                onChanged: (v) {
                  set.weight = v / 2;
                  onChanged();
                },
              ),
            ],
          },
        ],
      ),
    );
  }
}
