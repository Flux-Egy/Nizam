/// Achievements. Each badge has tiers (bronze → legend). Past the last
/// tier it keeps levelling up every [BadgeKind.step], so there is no
/// ceiling: a 345-day prayer streak shows 345, and a 1,000-day one keeps
/// climbing.
enum BadgeKind {
  prayerStreak([3, 7, 30, 40, 100, 365], 365),
  prayersOnTime([50, 200, 500, 1000, 2500, 5000], 2500),
  congregation([10, 40, 100, 300, 1000, 2000], 1000),
  khatmas([1, 2, 3, 5, 10, 20], 10),
  studyHours([10, 25, 50, 100, 250, 500], 250),
  studyStreak([3, 7, 14, 30, 60, 100], 100),
  workouts([5, 20, 50, 100, 200, 365], 200),
  gymWeeks([2, 4, 8, 12, 26, 52], 52),
  adhkarStreak([3, 7, 21, 40, 100, 365], 365),
  habitStreak([7, 21, 40, 66, 100, 365], 365),
  tasksDone([10, 50, 100, 250, 500, 1000], 500),
  challenges([1, 3, 5, 10, 25, 52], 26);

  const BadgeKind(this.tiers, this.step);

  /// Values needed for each tier, lowest first.
  final List<int> tiers;

  /// Extra value needed per level after the last tier.
  final int step;
}

/// The six named tiers, then "legend" levels without end.
enum BadgeTier { none, bronze, silver, gold, platinum, diamond, legend }

/// Where the user stands on one badge.
class BadgeProgress {
  const BadgeProgress(this.kind, this.value);

  final BadgeKind kind;

  /// The measured value: days, prayers, hours, etc. Unbounded.
  final int value;

  /// Tiers reached (0–6).
  int get tiersReached => kind.tiers.where((t) => value >= t).length;

  BadgeTier get tier => BadgeTier.values[tiersReached];

  /// 1 for the first legend level, 2 for the next, and so on; 0 before.
  int get legendLevel {
    final last = kind.tiers.last;
    return value < last ? 0 : 1 + (value - last) ~/ kind.step;
  }

  /// The value that unlocks the next tier or level.
  int get nextTarget {
    for (final t in kind.tiers) {
      if (value < t) return t;
    }
    return kind.tiers.last + legendLevel * kind.step;
  }

  /// The value the current tier or level started at.
  int get previousTarget {
    if (legendLevel > 0) return kind.tiers.last + (legendLevel - 1) * kind.step;
    final reached = tiersReached;
    return reached == 0 ? 0 : kind.tiers[reached - 1];
  }

  /// 0–1 progress towards [nextTarget].
  double get progress {
    final span = nextTarget - previousTarget;
    if (span <= 0) return 1;
    return ((value - previousTarget) / span).clamp(0, 1).toDouble();
  }

  bool get unlocked => tiersReached > 0;
}
