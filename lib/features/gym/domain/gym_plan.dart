import '../../../core/time/day.dart';
import 'workout.dart';

/// One suggested training day in the adaptive weekly plan.
class GymPlanDay {
  const GymPlanDay({required this.weekday, required this.kind});

  /// Monday = 1 … Sunday = 7.
  final int weekday;
  final GymPlanKind kind;
}

enum GymPlanKind { fullBody, push, pull, legs, upper, lower }

/// The adaptive weekly plan: how many days to train this week, and which
/// split, derived from how much you actually trained recently.
///
/// The plan adapts instead of being fixed: train more and it suggests more,
/// fall off and it suggests an easier re-entry rather than an intimidating
/// full schedule.
class GymPlan {
  const GymPlan({required this.days, required this.lastWeekTrained});

  final List<GymPlanDay> days;

  /// How many days the user trained in the week this plan adapts from.
  final int lastWeekTrained;

  /// Builds the plan from the workouts of the last 14 days.
  ///
  /// [recentWorkouts] only needs the training days; passing full workout
  /// objects keeps the caller simple.
  factory GymPlan.from(List<Workout> recentWorkouts, DateTime today) {
    // Saturday is the first day of the week, like the rest of the app.
    final thisWeekStart = addDays(today, -((today.weekday + 1) % 7));
    final lastWeekStart = addDays(thisWeekStart, -7);
    final trainedLastWeek = {
      for (final w in recentWorkouts)
        if (!w.day.isBefore(lastWeekStart) && w.day.isBefore(thisWeekStart))
          dayKey(w.day),
    }.length;

    // The target adapts to momentum: match last week, nudging up when it
    // went well and easing off when it did not, bounded to 2–5 days.
    final target = (trainedLastWeek + (trainedLastWeek >= 3 ? 1 : 0)).clamp(
      2,
      5,
    );

    return GymPlan(
      days: _layout(
        target,
        skipWeekdays: {
          // Days already trained this week are not suggested again.
          for (final w in recentWorkouts)
            if (!w.day.isBefore(thisWeekStart)) w.day.weekday,
        },
      ),
      lastWeekTrained: trainedLastWeek,
    );
  }

  static List<GymPlanDay> _layout(
    int target, {
    required Set<int> skipWeekdays,
  }) {
    // Spread sessions over the week (Saturday-first, like the app).
    const slots = {
      2: [DateTime.saturday, DateTime.tuesday],
      3: [DateTime.saturday, DateTime.monday, DateTime.wednesday],
      4: [
        DateTime.saturday,
        DateTime.sunday,
        DateTime.tuesday,
        DateTime.thursday,
      ],
      5: [
        DateTime.saturday,
        DateTime.sunday,
        DateTime.monday,
        DateTime.wednesday,
        DateTime.thursday,
      ],
    };
    final weekdays = [
      for (final d in slots[target]!)
        if (!skipWeekdays.contains(d)) d,
    ];
    final kinds = switch (weekdays.length) {
      <= 2 => const [GymPlanKind.fullBody, GymPlanKind.fullBody],
      3 => const [GymPlanKind.push, GymPlanKind.pull, GymPlanKind.legs],
      _ => const [
        GymPlanKind.upper,
        GymPlanKind.lower,
        GymPlanKind.push,
        GymPlanKind.legs,
        GymPlanKind.fullBody,
      ],
    };
    return [
      for (var i = 0; i < weekdays.length; i++)
        GymPlanDay(weekday: weekdays[i], kind: kinds[i % kinds.length]),
    ];
  }
}
