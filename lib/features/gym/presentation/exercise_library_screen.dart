import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../data/exercise_library.dart';
import '../domain/exercise.dart';
import '../domain/workout.dart';
import 'gym_labels.dart';
import 'gym_providers.dart';

/// Opens the library to pick an exercise for a workout. Returns the chosen
/// exercise, or null.
Future<Exercise?> pickExercise(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<Exercise>(
      MaterialPageRoute(
        builder: (_) => const ExerciseLibraryScreen(picking: true),
      ),
    );

/// The exercise index: every exercise with its photo, searchable and
/// filtered by muscle group. Tap one to browse them all, one per page.
class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key, this.picking = false});

  /// Opened from the workout editor: tapping "add" returns the exercise.
  final bool picking;

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  MuscleGroup? _group;
  String _query = '';

  List<Exercise> get _filtered {
    final q = _query.trim().toLowerCase();
    return [
      for (final e in exerciseLibrary)
        if ((_group == null || e.group == _group) &&
            (q.isEmpty ||
                e.nameAr.contains(q) ||
                e.nameEn.toLowerCase().contains(q)))
          e,
    ];
  }

  Future<void> _open(List<Exercise> list, int index) async {
    final picked = await Navigator.of(context).push<Exercise>(
      MaterialPageRoute(
        builder: (_) => ExercisePagerScreen(
          exercises: list,
          initialIndex: index,
          picking: widget.picking,
        ),
      ),
    );
    if (picked != null && mounted) Navigator.of(context).pop(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final language = context.languageCode;
    final list = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.picking ? l10n.pickExercise : l10n.exerciseLibrary),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            sliver: SliverToBoxAdapter(
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: l10n.searchExercise,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final group in [null, ...MuscleGroup.values])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(
                          group == null
                              ? l10n.allExercises
                              : muscleGroupLabel(l10n, group),
                        ),
                        selected: _group == group,
                        onSelected: (_) => setState(() => _group = group),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.86,
              ),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final e = list[i];
                return AppCard(
                  padding: EdgeInsets.zero,
                  onTap: () => _open(list, i),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(18),
                          ),
                          child: Hero(
                            tag: 'exercise-${e.id}',
                            child: Image.asset(
                              e.image(0),
                              fit: BoxFit.cover,
                              cacheWidth: 360,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.name(language),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              muscleGroupLabel(l10n, e.group),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Browse exercises one per page: swipe, or jump with the thumbnail index
/// at the bottom. Each page shows the movement (its two photos alternate),
/// the muscles it works, how to do it, and the user's own history.
class ExercisePagerScreen extends ConsumerStatefulWidget {
  const ExercisePagerScreen({
    super.key,
    required this.exercises,
    required this.initialIndex,
    this.picking = false,
  });

  final List<Exercise> exercises;
  final int initialIndex;
  final bool picking;

  @override
  ConsumerState<ExercisePagerScreen> createState() =>
      _ExercisePagerScreenState();
}

class _ExercisePagerScreenState extends ConsumerState<ExercisePagerScreen> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late final ScrollController _thumbs = ScrollController();
  late int _index = widget.initialIndex;

  static const double _thumbWidth = 64;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerThumb());
  }

  @override
  void dispose() {
    _pages.dispose();
    _thumbs.dispose();
    super.dispose();
  }

  void _centerThumb() {
    if (!_thumbs.hasClients) return;
    final width = MediaQuery.sizeOf(context).width;
    final target = (_index * (_thumbWidth + 8)) - width / 2 + _thumbWidth / 2;
    _thumbs.animateTo(
      target.clamp(0, _thumbs.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _jump(int index) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce || (index - _index).abs() > 3) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final list = widget.exercises;
    final current = list[_index];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.indexOfTotal(_index + 1, list.length)),
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The index: a strip of thumbnails, one per exercise.
            SizedBox(
              height: _thumbWidth + 8,
              child: ListView.separated(
                key: const ValueKey('exercise-index'),
                controller: _thumbs,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => _jump(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _thumbWidth,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: i == _index ? scheme.primary : scheme.outlineVariant,
                        width: i == _index ? 3 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      list[i].image(0),
                      fit: BoxFit.cover,
                      cacheWidth: 128,
                    ),
                  ),
                ),
              ),
            ),
            if (widget.picking)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(current),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.addToWorkout),
                  ),
                ),
              ),
          ],
        ),
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: list.length,
        onPageChanged: (i) {
          setState(() => _index = i);
          _centerThumb();
        },
        itemBuilder: (context, i) => _ExercisePage(exercise: list[i]),
      ),
    );
  }
}

class _ExercisePage extends ConsumerWidget {
  const _ExercisePage({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.languageCode;
    final e = exercise;
    final history = exerciseHistory(
      ref.watch(workoutsProvider).value ?? const [],
      e,
    );

    Widget chip(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 3 / 2,
            child: Hero(
              tag: 'exercise-${e.id}',
              child: _Movement(exercise: e),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          e.name(language),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        if (language == 'ar')
          Text(e.nameEn, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            chip(muscleGroupLabel(l10n, e.group)),
            chip(exerciseKindLabel(l10n, e.kind)),
            for (final m in e.primaryMuscles) chip(muscleLabel(l10n, m)),
            chip(l10n.metLabel(NumberFormat('0.#').format(e.met))),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          highlighted: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.tips_and_updates_rounded, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(e.tipAr)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: l10n.yourHistory,
                icon: Icons.insights_rounded,
              ),
              if (history.isEmpty)
                Text(
                  l10n.noExerciseHistory,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              for (final (day, best) in history.take(6))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          DateFormat.MMMEd(l10n.localeName).format(day),
                        ),
                      ),
                      Text(
                        setSummary(l10n, e.kind, best),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(l10n.howToDoIt),
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, step) in e.instructionsEn.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${i + 1}. $step'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The two photos of an exercise, cross-fading from start to end position
/// and back, so the movement is clear at a glance. Tap to pause.
class _Movement extends StatefulWidget {
  const _Movement({required this.exercise});

  final Exercise exercise;

  @override
  State<_Movement> createState() => _MovementState();
}

class _MovementState extends State<_Movement> {
  int _frame = 0;
  bool _playing = true;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _timer = Timer.periodic(const Duration(milliseconds: 1300), (_) {
        if (_playing && mounted) setState(() => _frame = 1 - _frame);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() {
        _playing = !_playing;
        if (!_playing) _frame = 1 - _frame;
      }),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: Image.asset(
          widget.exercise.image(_frame),
          key: ValueKey(_frame),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }
}

/// The best set of [exercise] in each workout that had it, newest first.
List<(DateTime, WorkoutSet)> exerciseHistory(
  List<Workout> workouts,
  Exercise exercise,
) {
  final out = <(DateTime, WorkoutSet)>[];
  for (final w in workouts) {
    WorkoutSet? best;
    for (final s in w.sets) {
      if (findExercise(id: s.exerciseId, name: s.exercise)?.id != exercise.id) {
        continue;
      }
      if (best == null || setScore(s) > setScore(best)) best = s;
    }
    if (best != null) out.add((w.day, best));
  }
  return out;
}

/// How good a set is, comparable within one exercise: estimated one-rep
/// max for weights, reps for bodyweight, time for holds, distance for
/// cardio.
double setScore(WorkoutSet s) {
  if (s.distanceKm > 0) return s.distanceKm * 1000 + s.durationSeconds / 60;
  if (s.weightKg > 0) return s.estimatedMax;
  if (s.durationSeconds > 0 && s.reps == 0) return s.durationSeconds.toDouble();
  return s.reps.toDouble();
}
