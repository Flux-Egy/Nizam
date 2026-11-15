import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../growth_labels.dart';
import '../growth_providers.dart';

/// This week's challenge on Home: accept it, ask for another, then watch
/// the progress bar fill up.
class ChallengeCard extends ConsumerWidget {
  const ChallengeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(challengeProvider);
    final progress = ref.watch(challengeProgressProvider);
    final kind = state.kind;
    final done = progress >= kind.target;

    // Remember the win once, for the "challenges" badge.
    if (state.accepted && done && !state.completedThisWeek) {
      Future.microtask(
        () => ref.read(challengeProvider.notifier).markCompleted(),
      );
    }

    final color = done ? context.colors.success : scheme.primary;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.weeklyChallenge,
            icon: Icons.flag_rounded,
          ),
          Row(
            children: [
              Icon(kind.icon, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  kind.title(l10n),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: state.accepted
                ? Column(
                    key: const ValueKey('progress'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                          end: (progress / kind.target).clamp(0, 1).toDouble(),
                        ),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 10,
                            color: color,
                            backgroundColor: scheme.surfaceContainerHighest,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        done
                            ? l10n.challengeDone
                            : kind.progress(l10n, progress),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: done ? context.colors.success : null,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  )
                : Wrap(
                    key: const ValueKey('offer'),
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton(
                        onPressed: () =>
                            ref.read(challengeProvider.notifier).accept(),
                        child: Text(l10n.acceptChallenge),
                      ),
                      TextButton(
                        onPressed: () =>
                            ref.read(challengeProvider.notifier).another(),
                        child: Text(l10n.anotherChallenge),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
