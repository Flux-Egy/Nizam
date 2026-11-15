import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../growth_labels.dart';
import '../growth_providers.dart';

/// The live streaks on Home: a flame per area with its day count. Counts
/// have no limit. Tap to open the achievements.
class StreaksStrip extends ConsumerWidget {
  const StreaksStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final streaks = ref.watch(streaksProvider);
    final active = [
      for (final MapEntry(:key, :value) in streaks.entries)
        if (value.current > 0) (key, value),
    ]..sort((a, b) => b.$2.current.compareTo(a.$2.current));
    if (active.isEmpty) return const SizedBox.shrink();

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 12),
      onTap: () => context.push(AppRoutes.achievements),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.streaksTitle,
            icon: Icons.local_fire_department_rounded,
            actionLabel: l10n.seeAll,
            onAction: () => context.push(AppRoutes.achievements),
          ),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: active.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final (kind, streak) = active[i];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: context.colors.streak.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(kind.icon, color: context.colors.streak, size: 22),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 16,
                                color: context.colors.streak,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${streak.current}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            kind.label(l10n),
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
