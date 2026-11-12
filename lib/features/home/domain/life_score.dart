/// The parts of life that feed the daily "life score".
///
/// Each app module contributes one component. Modules that are not part of
/// the day yet (nothing planned in them) simply do not count.
enum ScoreArea { habits, tasks }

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

  /// Default weights. Habits weigh more than one-off tasks because showing
  /// up every day is what actually changes a life.
  static const Map<ScoreArea, double> weights = {
    ScoreArea.habits: 3,
    ScoreArea.tasks: 2,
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
  factory LifeScore.from({
    required int habitsDone,
    required int habitsTotal,
    required int tasksDone,
    required int tasksTotal,
  }) => LifeScore([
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
  ]);
}
