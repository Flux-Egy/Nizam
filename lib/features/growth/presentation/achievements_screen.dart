import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../l10n/l10n.dart';
import '../domain/badges.dart';
import 'growth_labels.dart';
import 'growth_providers.dart';

/// Streaks (current and best, without any upper limit) and badges.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final streaks = ref.watch(streaksProvider);
    final badges = ref.watch(badgesProvider);
    final unlocked = badges.where((b) => b.unlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.achievementsTitle),
        actions: [
          IconButton(
            key: const Key('open-thirty-day'),
            tooltip: l10n.thirtyDayTitle,
            icon: const Icon(Icons.flag_rounded),
            onPressed: () => context.push(AppRoutes.thirtyDay),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          FadeSlideIn(
            index: 0,
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: l10n.streaksTitle,
                    icon: Icons.local_fire_department_rounded,
                  ),
                  for (final MapEntry(key: kind, value: streak)
                      in streaks.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            kind.icon,
                            color: streak.current > 0
                                ? context.colors.streak
                                : theme.colorScheme.outline,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(kind.label(l10n))),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                kind.amount(l10n, streak.current),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                l10n.bestStreakValue(
                                  kind.amount(l10n, streak.best),
                                ),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              l10n.badgesUnlocked(unlocked, badges.length),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemCount: badges.length,
            itemBuilder: (context, i) => FadeSlideIn(
              index: i + 1,
              child: _BadgeTile(badge: badges[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile({required this.badge});

  final BadgeProgress badge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = tierColor(context, badge.tier);
    final unlocked = badge.unlocked;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProgressRing(
            progress: badge.progress,
            color: color,
            trackColor: theme.colorScheme.surfaceContainerHighest,
            size: 72,
            strokeWidth: 6,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: unlocked
                    ? RadialGradient(
                        colors: [
                          color.withValues(alpha: 0.35),
                          color.withValues(alpha: 0.12),
                        ],
                      )
                    : null,
                color: unlocked
                    ? null
                    : theme.colorScheme.surfaceContainerHighest,
              ),
              child: Icon(
                unlocked ? badge.kind.icon : Icons.lock_outline_rounded,
                color: unlocked ? color : theme.colorScheme.outline,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.kind.title(l10n),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tierName(l10n, badge),
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            l10n.progressOf(
              badge.kind.value(l10n, badge.value),
              badge.kind.value(l10n, badge.nextTarget),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
