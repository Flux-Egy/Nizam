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
    // Small phones get a slightly smaller ring so the text has room.
    final compact = MediaQuery.sizeOf(context).width < 380;

    return Container(
      padding: EdgeInsets.all(compact ? 16 : 20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProgressRing(
                progress: score.isEmpty ? 0 : percent / 100,
                color: scheme.onPrimary,
                trackColor: scheme.onPrimary.withValues(alpha: 0.22),
                size: compact ? 88 : 104,
                strokeWidth: compact ? 8 : 10,
                child: score.isEmpty
                    ? Icon(
                        Icons.rocket_launch_rounded,
                        color: scheme.onPrimary,
                        size: 34,
                      )
                    : TweenAnimationBuilder<double>(
                        tween: Tween(end: percent.toDouble()),
                        duration: const Duration(milliseconds: 900),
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
              SizedBox(width: compact ? 14 : 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.lifeScoreTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Text(
                        _message(l10n, score),
                        key: ValueKey(_message(l10n, score)),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!score.isEmpty) ...[
            const SizedBox(height: 14),
            // Below the ring, across the full width, so six areas still
            // fit in two or three short rows.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final component in score.active)
                  _ComponentChip(component: component),
              ],
            ),
          ],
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
      ScoreArea.prayers => (Icons.mosque_rounded, l10n.scorePrayers),
      ScoreArea.habits => (Icons.track_changes_rounded, l10n.navHabits),
      ScoreArea.tasks => (Icons.checklist_rounded, l10n.navTasks),
      ScoreArea.quran => (Icons.menu_book_rounded, l10n.scoreQuran),
      ScoreArea.study => (Icons.school_rounded, l10n.scoreStudy),
      ScoreArea.water => (Icons.water_drop_rounded, l10n.scoreWater),
      ScoreArea.move => (Icons.directions_run_rounded, l10n.scoreMove),
      ScoreArea.steps => (Icons.directions_walk_rounded, l10n.ringSteps),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        // Outlined rather than filled, so the label keeps the full contrast
        // of the card behind it.
        border: Border.all(color: scheme.onPrimary.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.onPrimary),
          const SizedBox(width: 5),
          // Flexible, so a large system font size shortens the label
          // instead of overflowing the card.
          Flexible(
            child: Text(
              '$label ${component.done}/${component.total}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
