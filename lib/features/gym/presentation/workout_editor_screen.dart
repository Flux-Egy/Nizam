import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../domain/workout.dart';
import 'gym_providers.dart';

/// Logs a new workout ([workoutId] = 'new') or edits an existing one.
class WorkoutEditorScreen extends ConsumerStatefulWidget {
  const WorkoutEditorScreen({super.key, required this.workoutId});

  final String workoutId;

  @override
  ConsumerState<WorkoutEditorScreen> createState() =>
      _WorkoutEditorScreenState();
}

/// An editable set row.
class _SetDraft {
  _SetDraft(String exercise, {this.reps = 10, this.weight = 0})
    : exercise = TextEditingController(text: exercise);

  final TextEditingController exercise;
  int reps;
  double weight;
}

class _WorkoutEditorScreenState extends ConsumerState<WorkoutEditorScreen> {
  final TextEditingController _name = TextEditingController();
  final List<_SetDraft> _sets = [];
  int _duration = 60;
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
    for (final s in existing.sets) {
      _sets.add(_SetDraft(s.exercise, reps: s.reps, weight: s.weightKg));
    }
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
          for (final e in template.exercises)
            for (var i = 0; i < 3; i++) _SetDraft(e),
        ]);
    });
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final now = ref.read(clockProvider)();
    final existing = _existing;
    await ref
        .read(gymRepositoryProvider)
        .save(
          Workout(
            id: existing?.id ?? newId(),
            day: existing?.day ?? dateOnly(now),
            name: _name.text.trim(),
            durationMinutes: _duration,
            createdAt: existing?.createdAt ?? now,
            sets: [
              for (final s in _sets)
                if (s.exercise.text.trim().isNotEmpty && s.reps > 0)
                  WorkoutSet(
                    exercise: s.exercise.text.trim(),
                    reps: s.reps,
                    weightKg: s.weight,
                  ),
            ],
          ),
        );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final workouts = ref.watch(workoutsProvider);
    if (!_isNew && !workouts.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _load(workouts.value ?? const []);
    final language = context.languageCode;
    // The best set of each exercise in the most recent other workout that
    // had it: the number to beat this time (progressive overload).
    final lastTime = <String, WorkoutSet>{};
    for (final w in workouts.value ?? const <Workout>[]) {
      if (w.id == widget.workoutId) continue;
      final bestHere = <String, WorkoutSet>{};
      for (final set in w.sets) {
        final key = set.exercise.toLowerCase();
        final best = bestHere[key];
        if (best == null ||
            set.estimatedMax > best.estimatedMax ||
            (set.estimatedMax == best.estimatedMax && set.reps > best.reps)) {
          bestHere[key] = set;
        }
      }
      // Workouts come newest first, so the first one seen wins.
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
          child: FilledButton(
            onPressed: _name.text.trim().isEmpty ? null : _save,
            child: Text(l10n.save),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
          const SizedBox(height: 12),
          for (final (index, set) in _sets.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: set.exercise,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: l10n.exerciseHint,
                              isDense: true,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.delete,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() {
                            _sets.removeAt(index).exercise.dispose();
                          }),
                        ),
                      ],
                    ),
                    if (lastTime[set.exercise.text.trim().toLowerCase()]
                        case final last?)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.beatLastTime(
                            last.weightKg % 1 == 0
                                ? '${last.weightKg.toInt()}'
                                : '${last.weightKg}',
                            last.reps,
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    NumberStepper(
                      label: l10n.reps,
                      value: set.reps,
                      min: 1,
                      max: 100,
                      onChanged: (v) => setState(() => set.reps = v),
                    ),
                    NumberStepper(
                      label: l10n.weightKg,
                      value: (set.weight * 2).round(),
                      step: 5,
                      max: 1000,
                      format: (v) => v.isEven ? '${v ~/ 2}' : '${v / 2}',
                      onChanged: (v) => setState(() => set.weight = v / 2),
                    ),
                  ],
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              final last = _sets.lastOrNull;
              _sets.add(
                _SetDraft(
                  last?.exercise.text ?? '',
                  reps: last?.reps ?? 10,
                  weight: last?.weight ?? 0,
                ),
              );
            }),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addSet),
          ),
        ],
      ),
    );
  }
}
