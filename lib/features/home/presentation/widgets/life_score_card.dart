import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/progress_ring.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/life_score.dart';
import '../home_providers.dart';

/// The hero card of the Home screen: today's score as an animated ring.
class LifeScoreCard extends ConsumerWidget {
  const LifeScoreCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final score = ref.watch(lifeScoreProvider);
    final percent = score.percent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [scheme.primary, scheme.tertiary],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: score.isEmpty ? 0 : percent / 100,
            color: scheme.onPrimary,
            trackColor: scheme.onPrimary.withValues(alpha: 0.22),
            size: 104,
            child: score.isEmpty
                ? Icon(
                    Icons.rocket_launch_rounded,
                    color: scheme.onPrimary,
                    size: 34,
                  )
                : TweenAnimationBuilder<double>(
                    tween: Tween(end: percent.toDouble()),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => Text(
                      '${value.round()}%',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.lifeScoreTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _message(l10n, score),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                if (!score.isEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final component in score.active)
                        _ComponentChip(component: component),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _message(AppLocalizations l10n, LifeScore score) {
    if (score.isEmpty) return l10n.scoreEmpty;
    final percent = score.percent;
    if (percent >= 100) return l10n.scorePerfect;
    if (percent >= 75) return l10n.scoreGreat;
    if (percent >= 40) return l10n.scoreGood;
    if (percent > 0) return l10n.scoreStarted;
    return l10n.scoreZero;
  }
}

class _ComponentChip extends StatelessWidget {
  const _ComponentChip({required this.component});

  final ScoreComponent component;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (icon, label) = switch (component.area) {
      ScoreArea.habits => (Icons.track_changes_rounded, l10n.navHabits),
      ScoreArea.tasks => (Icons.checklist_rounded, l10n.navTasks),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.onPrimary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.onPrimary),
          const SizedBox(width: 5),
          Text(
            '$label ${component.done}/${component.total}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
