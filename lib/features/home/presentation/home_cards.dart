import '../../../l10n/l10n.dart';

/// The Home cards the user can switch off in Appearance → Home layout.
/// The greeting and the life score always stay.
enum HomeCard {
  quickActions,
  streaks,
  prayers,
  quote,
  tasks,
  habits,
  challenge,
  modules,
}

String homeCardLabel(AppLocalizations l10n, HomeCard card) => switch (card) {
  HomeCard.quickActions => l10n.quickActionsTitle,
  HomeCard.streaks => l10n.streaksTitle,
  HomeCard.prayers => l10n.todayPrayersTitle,
  HomeCard.quote => l10n.homeCardQuote,
  HomeCard.tasks => l10n.todayTasksTitle,
  HomeCard.habits => l10n.todayHabitsTitle,
  HomeCard.challenge => l10n.weeklyChallenge,
  HomeCard.modules => l10n.modulesTitle,
};
