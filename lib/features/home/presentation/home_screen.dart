import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../l10n/l10n.dart';
import '../../prayer/presentation/widgets/today_prayers_card.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../growth/presentation/growth_providers.dart';
import '../../growth/presentation/widgets/challenge_card.dart';
import '../../growth/presentation/widgets/streaks_strip.dart';
import 'home_cards.dart';
import 'widgets/life_score_card.dart';
import 'widgets/modules_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/quote_card.dart';
import 'widgets/today_habits_card.dart';
import 'widgets/today_tasks_card.dart';

/// The "Today" dashboard: one glance at how the day is going.
///
/// Each app module contributes a card here. Cards are plain widgets in a
/// list, so adding a module's card is a one-line change.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasLocation = ref.watch(
      settingsProvider.select((s) => s.prayerLocation != null),
    );
    // The streak strip only appears once there is a streak to show.
    final hasStreak = ref.watch(
      streaksProvider.select((s) => s.values.any((v) => v.current > 0)),
    );
    final hidden = ref.watch(settingsProvider.select((s) => s.hiddenHomeCards));
    bool show(HomeCard card) => !hidden.contains(card.name);
    final cards = <Widget>[
      const _Header(),
      const LifeScoreCard(),
      if (show(HomeCard.quickActions)) const QuickActions(),
      if (hasStreak && show(HomeCard.streaks)) const StreaksStrip(),
      // Prayer times need a location; until one is set the worship tab
      // asks for it instead.
      if (hasLocation && show(HomeCard.prayers))
        const TodayPrayersCard(showSeeAll: true, compact: true),
      if (show(HomeCard.quote)) const QuoteCard(),
      if (show(HomeCard.tasks)) const TodayTasksCard(),
      if (show(HomeCard.habits)) const TodayHabitsCard(),
      if (show(HomeCard.challenge)) const ChallengeCard(),
      if (show(HomeCard.modules)) const ModulesCard(),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: cards.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          // Keyed by card type, so a card appearing or disappearing above
          // does not make the ones below replay their entrance.
          itemBuilder: (context, index) => FadeSlideIn(
            key: ValueKey(cards[index].runtimeType),
            index: index,
            child: cards[index],
          ),
        ),
      ),
    );
  }
}

/// Greeting and today's date.
class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final hour = ref.watch(clockProvider)().hour;
    final name = ref.watch(settingsProvider.select((s) => s.displayName));

    final greeting = switch (hour) {
      >= 4 && < 12 => l10n.greetingMorning,
      >= 12 && < 17 => l10n.greetingAfternoon,
      _ => l10n.greetingEvening,
    };

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 0, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.MMMMEEEEd(l10n.localeName).format(today),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  name.isEmpty
                      ? greeting
                      : l10n.greetingWithName(greeting, name),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            key: const Key('open-search'),
            tooltip: l10n.searchTitle,
            onPressed: () => context.push(AppRoutes.search),
            icon: const Icon(Icons.search_rounded),
          ),
          const SizedBox(width: 6),
          // Settings live here now; their tab went to Health.
          IconButton.filledTonal(
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
    );
  }
}
