import '../../../core/time/day.dart';

/// What the recovery section records: an urge the user got through (or gave
/// in to), or a slip logged on its own.
enum RecoveryEventKind { urge, slip }

/// How an urge ended.
enum RecoveryOutcome { passed, slipped }

/// The situations that usually come before an urge.
///
/// The list is short on purpose: the picker is used one-handed, at night, in
/// a hurry, so it has to be one tap, not a form.
enum RecoveryTrigger {
  alone,
  bored,
  stressed,
  lateNight,
  phoneInBed,
  images,
  socialMedia,
  tired,
  other,
}

/// The two kinds of row in the user's own plan: why he is doing this, and
/// what he can do instead for a minute.
enum RecoveryPlanKind { reason, action }

/// How strong the urge was, in three taps.
enum RecoveryIntensity { light, medium, strong }

/// One logged moment.
class RecoveryEvent {
  const RecoveryEvent({
    required this.id,
    required this.kind,
    required this.at,
    this.intensity = RecoveryIntensity.medium,
    this.trigger,
    this.outcome,
    this.actionTaken = '',
    this.note = '',
  });

  final String id;
  final RecoveryEventKind kind;
  final DateTime at;
  final RecoveryIntensity intensity;
  final RecoveryTrigger? trigger;
  final RecoveryOutcome? outcome;
  final String actionTaken;
  final String note;

  bool get isUrge => kind == RecoveryEventKind.urge;
  bool get isSlip => kind == RecoveryEventKind.slip;

  /// A slip either logged as one, or an urge that ended in one.
  bool get countsAsSlip => isSlip || outcome == RecoveryOutcome.slipped;

  bool get wasResisted => outcome == RecoveryOutcome.passed;
}

/// A reason or a replacement action the user wrote (or one of the built-in
/// actions, kept as a key so it can be translated).
class RecoveryPlanItem {
  const RecoveryPlanItem({
    required this.id,
    required this.kind,
    required this.label,
    this.builtin = false,
    this.sortOrder = 0,
    this.timesUsed = 0,
    this.timesHelped = 0,
  });

  final String id;
  final RecoveryPlanKind kind;

  /// The user's own words, or the key of a built-in action (`action_water`).
  final String label;
  final bool builtin;
  final int sortOrder;
  final int timesUsed;
  final int timesHelped;

  /// How often this action actually got him through, from 0 to 1.
  double get helpRate => timesUsed == 0 ? 0 : timesHelped / timesUsed;
}

/// The built-in replacement actions, in the order they are seeded.
///
/// Everything here can be started in under a minute and needs nothing but the
/// phone and the room he is already in.
const List<String> builtinActionKeys = [
  'action_water',
  'action_leave',
  'action_pushups',
  'action_wudu',
  'action_walk',
  'action_shower',
  'action_write',
  'action_call',
];

/// The one-time "make it harder to reach" checklist.
const List<String> frictionStepKeys = [
  'step_app_timers',
  'step_block_sites',
  'step_grayscale',
  'step_phone_out',
  'step_safe_search',
  'step_clean_feed',
  'step_tell_someone',
];

/// Everything the hub shows, computed only from the user's own log.
class RecoveryStats {
  const RecoveryStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.urgesThisWeek,
    required this.slipsThisWeek,
    required this.totalUrges,
    required this.resistedUrges,
    required this.totalSlips,
    required this.triggerCounts,
    required this.hourly,
    required this.riskiestHour,
    required this.lastSlip,
    required this.firstDay,
  });

  /// Days since the last slip (0 if it happened today).
  final int currentStreak;

  /// The longest clean run so far.
  final int bestStreak;
  final int urgesThisWeek;
  final int slipsThisWeek;
  final int totalUrges;
  final int resistedUrges;
  final int totalSlips;

  /// How many times each trigger showed up, most common first.
  final Map<RecoveryTrigger, int> triggerCounts;

  /// Urges per hour of the day, 24 entries.
  final List<int> hourly;

  /// The hour of the day with the most urges, or null before any log.
  final int? riskiestHour;
  final DateTime? lastSlip;
  final DateTime? firstDay;

  /// Share of urges he got through, from 0 to 1.
  double get resistedShare =>
      totalUrges == 0 ? 0 : resistedUrges / totalUrges;

  /// The three triggers that show up most, for the patterns card.
  List<MapEntry<RecoveryTrigger, int>> get topTriggers => triggerCounts.entries
      .toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  bool get isEmpty => totalUrges == 0 && totalSlips == 0;
}

/// Computes [RecoveryStats] from the raw log.
///
/// Kept as a plain function so the maths can be tested without a database.
RecoveryStats computeRecoveryStats({
  required List<RecoveryEvent> events,
  required DateTime today,
}) {
  final todayDay = dateOnly(today);
  final urges = [for (final e in events) if (e.isUrge) e];
  final slips = [for (final e in events) if (e.countsAsSlip) e]
    ..sort((a, b) => a.at.compareTo(b.at));

  DateTime? firstDay;
  for (final e in events) {
    final day = dateOnly(e.at);
    if (firstDay == null || day.isBefore(firstDay)) firstDay = day;
  }

  // The streak is the run of clean days since the last slip. Before any slip
  // it runs from the first thing he ever logged, so the number means the same
  // thing on day one and on day ninety.
  var current = 0;
  if (slips.isEmpty) {
    if (firstDay != null) current = daysBetween(firstDay, todayDay);
  } else {
    current = daysBetween(dateOnly(slips.last.at), todayDay);
    if (current < 0) current = 0;
  }

  var best = current;
  if (slips.isNotEmpty && firstDay != null) {
    var previous = firstDay;
    for (final slip in slips) {
      final day = dateOnly(slip.at);
      final gap = daysBetween(previous, day);
      if (gap > best) best = gap;
      previous = day;
    }
  }

  final weekStart = startOfWeek(todayDay);
  var urgesThisWeek = 0;
  var slipsThisWeek = 0;
  final triggerCounts = <RecoveryTrigger, int>{};
  final hourly = List<int>.filled(24, 0);
  var resisted = 0;

  for (final urge in urges) {
    if (!dateOnly(urge.at).isBefore(weekStart)) urgesThisWeek++;
    if (urge.wasResisted) resisted++;
    hourly[urge.at.hour]++;
    final trigger = urge.trigger;
    if (trigger != null) {
      triggerCounts[trigger] = (triggerCounts[trigger] ?? 0) + 1;
    }
  }
  for (final slip in slips) {
    if (!dateOnly(slip.at).isBefore(weekStart)) slipsThisWeek++;
  }

  int? riskiest;
  var mostInAnHour = 0;
  for (var hour = 0; hour < hourly.length; hour++) {
    if (hourly[hour] > mostInAnHour) {
      mostInAnHour = hourly[hour];
      riskiest = hour;
    }
  }

  return RecoveryStats(
    currentStreak: current,
    bestStreak: best,
    urgesThisWeek: urgesThisWeek,
    slipsThisWeek: slipsThisWeek,
    totalUrges: urges.length,
    resistedUrges: resisted,
    totalSlips: slips.length,
    triggerCounts: triggerCounts,
    hourly: hourly,
    riskiestHour: riskiest,
    lastSlip: slips.isEmpty ? null : slips.last.at,
    firstDay: firstDay,
  );
}

/// The minutes-after-midnight a reminder should fire at: the user's own risky
/// hour when there is enough log to trust it, otherwise the hour he set.
int reminderMinuteFor(RecoveryStats stats, {required int fallbackMinutes}) {
  final hour = stats.riskiestHour;
  if (hour == null || stats.totalUrges < 3) return fallbackMinutes;
  return hour * 60;
}
