import '../../../core/time/day.dart';

/// The meal a food entry belongs to.
enum MealType { breakfast, lunch, dinner, snack }

/// One thing eaten, with optional calories and protein.
class Meal {
  const Meal({
    required this.id,
    required this.day,
    required this.name,
    required this.type,
    required this.createdAt,
    this.calories = 0,
    this.proteinGrams = 0,
    this.carbsGrams = 0,
    this.fatGrams = 0,
  });

  final String id;
  final DateTime day;
  final String name;
  final MealType type;
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final DateTime createdAt;
}

/// The once-a-day check-in: water, sleep, mood and energy.
///
/// Every field is optional; the user fills in what they want to track.
class DayLog {
  const DayLog({
    required this.day,
    this.waterGlasses = 0,
    this.bedtimeMinutes,
    this.wakeMinutes,
    this.sleepQuality,
    this.mood,
    this.energy,
    this.note = '',
  });

  final DateTime day;
  final int waterGlasses;

  /// Minutes after midnight the user went to bed the night before [day]
  /// (e.g. 23:30 → 1410, 00:45 → 45).
  final int? bedtimeMinutes;

  /// Minutes after midnight the user woke up on [day].
  final int? wakeMinutes;

  /// 1 (awful) … 5 (great).
  final int? sleepQuality;
  final int? mood;
  final int? energy;
  final String note;

  String get key => dayKey(day);

  /// Hours slept, from bedtime to wake time (crossing midnight if needed).
  double? get sleepHours {
    final bed = bedtimeMinutes;
    final wake = wakeMinutes;
    if (bed == null || wake == null) return null;
    var minutes = wake - bed;
    if (minutes <= 0) minutes += 24 * 60;
    return minutes / 60;
  }

  DayLog copyWith({
    int? waterGlasses,
    int? Function()? bedtimeMinutes,
    int? Function()? wakeMinutes,
    int? Function()? sleepQuality,
    int? Function()? mood,
    int? Function()? energy,
    String? note,
  }) => DayLog(
    day: day,
    waterGlasses: waterGlasses ?? this.waterGlasses,
    bedtimeMinutes: bedtimeMinutes == null
        ? this.bedtimeMinutes
        : bedtimeMinutes(),
    wakeMinutes: wakeMinutes == null ? this.wakeMinutes : wakeMinutes(),
    sleepQuality: sleepQuality == null ? this.sleepQuality : sleepQuality(),
    mood: mood == null ? this.mood : mood(),
    energy: energy == null ? this.energy : energy(),
    note: note ?? this.note,
  );
}

/// Steps, distance, active calories and heart rate for one day.
class HealthDay {
  const HealthDay({
    required this.day,
    this.steps = 0,
    this.distanceM = 0,
    this.activeKcal = 0,
    this.avgHr,
    this.restingHr,
    this.source = '',
  });

  final DateTime day;
  final int steps;
  final double distanceM;
  final int activeKcal;
  final int? avgHr;
  final int? restingHr;

  /// `health_connect`, `sensor` or `manual`.
  final String source;

  String get key => dayKey(day);
}
