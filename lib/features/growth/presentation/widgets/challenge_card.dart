import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../growth_labels.dart';
import '../../domain/challenges.dart';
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
          SectionHeader(title: l10n.weeklyChallenge, icon: Icons.flag_rounded),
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
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                _shareCode(context, kind, progress, state),
                            icon: const Icon(Icons.ios_share_rounded, size: 18),
                            label: Text(l10n.challengeShare),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _compare(context, l10n, progress, state),
                            icon: const Icon(
                              Icons.people_outline_rounded,
                              size: 18,
                            ),
                            label: Text(l10n.challengeCompare),
                          ),
                        ],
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

  void _shareCode(
    BuildContext context,
    ChallengeKind kind,
    int progress,
    ChallengeState state,
  ) {
    final l10n = context.l10n;
    final code = encodeChallengeCode(kind, progress, state.weekStart);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.challengeCodeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.challengeCodeHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              SharePlus.instance.share(
                ShareParams(
                  text: l10n.challengeShareText(kind.title(l10n), code),
                ),
              );
            },
            child: Text(l10n.challengeShare),
          ),
        ],
      ),
    );
  }

  Future<void> _compare(
    BuildContext context,
    AppLocalizations l10n,
    int myProgress,
    ChallengeState state,
  ) async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.challengeEnterCode),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'NZM-1234567'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.challengeCompare),
          ),
        ],
      ),
    );
    if (code == null || !context.mounted) return;
    final friend = decodeChallengeCode(code);
    if (friend == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.challengeCodeInvalid)));
      return;
    }
    final sameWeek = dayKey(friend.weekStart) == dayKey(state.weekStart);
    final sameKind = friend.kind == state.kind;
    final String verdict;
    if (!sameWeek) {
      verdict = l10n.challengeOtherWeek;
    } else if (!sameKind) {
      verdict = l10n.challengeOtherKind;
    } else if (myProgress > friend.progress) {
      verdict = l10n.challengeAhead;
    } else if (myProgress < friend.progress) {
      verdict = l10n.challengeBehind;
    } else {
      verdict = l10n.challengeTied;
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(verdict),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.challengeYou}: '
              '${state.kind.title(l10n)} — '
              '${state.kind.progress(l10n, myProgress)}',
            ),
            const SizedBox(height: 6),
            Text(
              '${l10n.challengeFriend}: '
              '${friend.kind.title(l10n)} — '
              '${friend.kind.progress(l10n, friend.progress)}',
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.challengeDone2),
          ),
        ],
      ),
    );
  }
}
