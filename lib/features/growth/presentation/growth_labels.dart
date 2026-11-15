import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../l10n/l10n.dart';
import '../domain/badges.dart';
import '../domain/challenges.dart';
import 'growth_providers.dart';

extension BadgeKindUi on BadgeKind {
  String title(AppLocalizations l10n) => switch (this) {
    BadgeKind.prayerStreak => l10n.badgePrayerStreak,
    BadgeKind.prayersOnTime => l10n.badgePrayersOnTime,
    BadgeKind.congregation => l10n.badgeCongregation,
    BadgeKind.khatmas => l10n.badgeKhatmas,
    BadgeKind.studyHours => l10n.badgeStudyHours,
    BadgeKind.studyStreak => l10n.badgeStudyStreak,
    BadgeKind.workouts => l10n.badgeWorkouts,
    BadgeKind.gymWeeks => l10n.badgeGymWeeks,
    BadgeKind.adhkarStreak => l10n.badgeAdhkarStreak,
    BadgeKind.habitStreak => l10n.badgeHabitStreak,
    BadgeKind.tasksDone => l10n.badgeTasksDone,
    BadgeKind.challenges => l10n.badgeChallenges,
  };

  /// "345 days", "1,200 prayers"…
  String value(AppLocalizations l10n, int v) => switch (this) {
    BadgeKind.prayerStreak ||
    BadgeKind.studyStreak ||
    BadgeKind.adhkarStreak ||
    BadgeKind.habitStreak => l10n.daysCount(v),
    BadgeKind.gymWeeks => l10n.weeksCount(v),
    BadgeKind.studyHours => l10n.hoursCount(v),
    _ => '$v',
  };

  IconData get icon => switch (this) {
    BadgeKind.prayerStreak => Icons.mosque_rounded,
    BadgeKind.prayersOnTime => Icons.alarm_on_rounded,
    BadgeKind.congregation => Icons.groups_rounded,
    BadgeKind.khatmas => Icons.auto_stories_rounded,
    BadgeKind.studyHours => Icons.school_rounded,
    BadgeKind.studyStreak => Icons.local_fire_department_rounded,
    BadgeKind.workouts => Icons.fitness_center_rounded,
    BadgeKind.gymWeeks => Icons.calendar_month_rounded,
    BadgeKind.adhkarStreak => Icons.auto_awesome_rounded,
    BadgeKind.habitStreak => Icons.track_changes_rounded,
    BadgeKind.tasksDone => Icons.task_alt_rounded,
    BadgeKind.challenges => Icons.flag_rounded,
  };
}

String tierName(AppLocalizations l10n, BadgeProgress badge) =>
    switch (badge.tier) {
      BadgeTier.none => l10n.tierLocked,
      BadgeTier.bronze => l10n.tierBronze,
      BadgeTier.silver => l10n.tierSilver,
      BadgeTier.gold => l10n.tierGold,
      BadgeTier.platinum => l10n.tierPlatinum,
      BadgeTier.diamond => l10n.tierDiamond,
      BadgeTier.legend => l10n.tierLegend(badge.legendLevel),
    };

Color tierColor(BuildContext context, BadgeTier tier) {
  final c = context.colors;
  return switch (tier) {
    BadgeTier.none => Theme.of(context).colorScheme.outline,
    BadgeTier.bronze => c.brown,
    BadgeTier.silver => c.slate,
    BadgeTier.gold => c.gold,
    BadgeTier.platinum => c.blue,
    BadgeTier.diamond => c.purple,
    BadgeTier.legend => c.red,
  };
}

extension StreakKindUi on StreakKind {
  String label(AppLocalizations l10n) => switch (this) {
    StreakKind.prayers => l10n.streakPrayers,
    StreakKind.study => l10n.streakStudy,
    StreakKind.quran => l10n.streakQuran,
    StreakKind.adhkar => l10n.streakAdhkar,
    StreakKind.gym => l10n.streakGym,
    StreakKind.habits => l10n.streakHabits,
    StreakKind.goodDays => l10n.streakGoodDays,
  };

  /// Gym streaks count weeks; every other one counts days.
  String amount(AppLocalizations l10n, int n) =>
      this == StreakKind.gym ? l10n.weeksCount(n) : l10n.daysCount(n);

  IconData get icon => switch (this) {
    StreakKind.prayers => Icons.mosque_rounded,
    StreakKind.study => Icons.school_rounded,
    StreakKind.quran => Icons.menu_book_rounded,
    StreakKind.adhkar => Icons.auto_awesome_rounded,
    StreakKind.gym => Icons.fitness_center_rounded,
    StreakKind.habits => Icons.track_changes_rounded,
    StreakKind.goodDays => Icons.star_rounded,
  };
}

extension ChallengeKindUi on ChallengeKind {
  String title(AppLocalizations l10n) => switch (this) {
    ChallengeKind.fiveOnTimeDays => l10n.challengeFiveOnTime,
    ChallengeKind.fajrEveryDay => l10n.challengeFajr,
    ChallengeKind.quranPages => l10n.challengeQuran,
    ChallengeKind.studyMinutes => l10n.challengeStudy,
    ChallengeKind.workouts => l10n.challengeWorkouts,
    ChallengeKind.adhkarDays => l10n.challengeAdhkar,
    ChallengeKind.waterDays => l10n.challengeWater,
    ChallengeKind.sleepNights => l10n.challengeSleep,
    ChallengeKind.congregation => l10n.challengeCongregation,
  };

  IconData get icon => switch (this) {
    ChallengeKind.fiveOnTimeDays ||
    ChallengeKind.fajrEveryDay ||
    ChallengeKind.congregation => Icons.mosque_rounded,
    ChallengeKind.quranPages => Icons.menu_book_rounded,
    ChallengeKind.studyMinutes => Icons.school_rounded,
    ChallengeKind.workouts => Icons.fitness_center_rounded,
    ChallengeKind.adhkarDays => Icons.auto_awesome_rounded,
    ChallengeKind.waterDays => Icons.water_drop_rounded,
    ChallengeKind.sleepNights => Icons.bedtime_rounded,
  };

  /// Progress as text: minutes are shown as hours.
  String progress(AppLocalizations l10n, int value) =>
      this == ChallengeKind.studyMinutes
      ? l10n.progressOf('${value ~/ 60}', '${target ~/ 60}')
      : l10n.progressOf('$value', '$target');
}
