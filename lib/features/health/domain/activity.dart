/// Everyday activities outside the gym, each with its MET value (energy
/// use relative to sitting still) from the Compendium of Physical
/// Activities.
enum ActivityType {
  walking(3.5),
  briskWalking(4.3),
  running(9.8),
  cycling(7.5),
  swimming(7.0),
  football(7.0),
  basketball(6.5),
  jumpRope(11.8),
  hiking(6.0),
  yoga(2.5),
  stairs(8.0),
  housework(3.3),
  other(5.0);

  const ActivityType(this.met);

  final double met;

  /// Activities where distance makes sense.
  bool get hasDistance =>
      this == walking ||
      this == briskWalking ||
      this == running ||
      this == cycling ||
      this == swimming ||
      this == hiking;
}

/// An activity done on a day.
class Activity {
  const Activity({
    required this.id,
    required this.day,
    required this.type,
    required this.minutes,
    required this.createdAt,
    this.distanceKm = 0,
    this.calories = 0,
  });

  final String id;
  final DateTime day;
  final ActivityType type;
  final int minutes;
  final double distanceKm;

  /// Estimated when saved, from the user's weight at the time.
  final int calories;
  final DateTime createdAt;
}

/// A weigh-in.
class WeightEntry {
  const WeightEntry({required this.day, required this.weightKg});

  final DateTime day;
  final double weightKg;
}

/// The body measurements logged on one day. Every field is optional.
class Measurement {
  const Measurement({
    required this.day,
    this.waistCm,
    this.chestCm,
    this.hipsCm,
    this.armCm,
  });

  final DateTime day;
  final double? waistCm;
  final double? chestCm;
  final double? hipsCm;
  final double? armCm;

  bool get isEmpty =>
      waistCm == null && chestCm == null && hipsCm == null && armCm == null;

  Measurement copyWith({
    double? Function()? waistCm,
    double? Function()? chestCm,
    double? Function()? hipsCm,
    double? Function()? armCm,
  }) => Measurement(
    day: day,
    waistCm: waistCm == null ? this.waistCm : waistCm(),
    chestCm: chestCm == null ? this.chestCm : chestCm(),
    hipsCm: hipsCm == null ? this.hipsCm : hipsCm(),
    armCm: armCm == null ? this.armCm : armCm(),
  );
}
