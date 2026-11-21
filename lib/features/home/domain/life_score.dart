/// The parts of life that feed the daily "life score".
///
/// Each app module contributes one component. Modules that are not part of
/// the day yet (nothing planned in them) simply do not count.
enum ScoreArea { prayers, habits, tasks, quran, study, water, move, steps }

/// One area's progress for the day, e.g. "3 of 5 habits done".
class ScoreComponent {
  const ScoreComponent({
    required this.area,
    required this.done,
    required this.total,
    required this.weight,
  });

  final ScoreArea area;
  final int done;
  final int total;

  /// How much this area matters relative to the others.
  final double weight;

  /// False when there was nothing to do in this area today.
  bool get isActive => total > 0;

  /// 0–1 progress.
  double get ratio => isActive ? (done / total).clamp(0, 1).toDouble() : 0;
}

/// A single 0–100 number summarising how the day is going.
class LifeScore {
  const LifeScore(this.components);

  /// Default weights. Prayer comes first. Habits weigh more than one-off
  /// tasks because showing up every day is what actually changes a life.
  static const Map<ScoreArea, double> weights = {
    ScoreArea.prayers: 4,
    ScoreArea.habits: 3,
    ScoreArea.tasks: 2,
    ScoreArea.quran: 2,
    ScoreArea.study: 2,
    ScoreArea.water: 1,
    ScoreArea.move: 2,
    ScoreArea.steps: 2,
  };

  final List<ScoreComponent> components;

  Iterable<ScoreComponent> get active => components.where((c) => c.isActive);

  /// True when no area has anything planned, so there is nothing to score.
  bool get isEmpty => active.isEmpty;

  /// Weighted average of the active components, 0–100.
  int get percent {
    var weighted = 0.0;
    var totalWeight = 0.0;
    for (final component in active) {
      weighted += component.ratio * component.weight;
      totalWeight += component.weight;
    }
    return totalWeight == 0 ? 0 : (weighted / totalWeight * 100).round();
  }

  /// Convenience constructor applying the default [weights].
  ///
  /// Prayers count only those whose time has already begun; Quran counts
  /// pages read against the daily goal.
  factory LifeScore.from({
    required int habitsDone,
    required int habitsTotal,
    required int tasksDone,
    required int tasksTotal,
    int prayersDone = 0,
    int prayersTotal = 0,
    int quranDone = 0,
    int quranTotal = 0,
    int studyDone = 0,
    int studyTotal = 0,
    int waterDone = 0,
    int waterTotal = 0,
    int moveDone = 0,
    int moveTotal = 0,
    int stepsDone = 0,
    int stepsTotal = 0,
  }) => LifeScore([
    ScoreComponent(
      area: ScoreArea.prayers,
      done: prayersDone,
      total: prayersTotal,
      weight: weights[ScoreArea.prayers]!,
    ),
    ScoreComponent(
      area: ScoreArea.habits,
      done: habitsDone,
      total: habitsTotal,
      weight: weights[ScoreArea.habits]!,
    ),
    ScoreComponent(
      area: ScoreArea.tasks,
      done: tasksDone,
      total: tasksTotal,
      weight: weights[ScoreArea.tasks]!,
    ),
    ScoreComponent(
      area: ScoreArea.quran,
      done: quranDone,
      total: quranTotal,
      weight: weights[ScoreArea.quran]!,
    ),
    ScoreComponent(
      area: ScoreArea.study,
      done: studyDone,
      total: studyTotal,
      weight: weights[ScoreArea.study]!,
    ),
    ScoreComponent(
      area: ScoreArea.water,
      done: waterDone,
      total: waterTotal,
      weight: weights[ScoreArea.water]!,
    ),
    ScoreComponent(
      area: ScoreArea.move,
      done: moveDone,
      total: moveTotal,
      weight: weights[ScoreArea.move]!,
    ),
    ScoreComponent(
      area: ScoreArea.steps,
      done: stepsDone,
      total: stepsTotal,
      weight: weights[ScoreArea.steps]!,
    ),
  ]);
}
