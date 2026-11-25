import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../l10n/l10n.dart';
import 'tasbeeh_providers.dart';

/// The tasbeeh counter: one big tap target, a round target (33/100/1000 or
/// open-ended), and a lifetime total.
class TasbeehScreen extends ConsumerWidget {
  const TasbeehScreen({super.key});

  static const List<int> targets = [33, 100, 1000, 0];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(tasbeehProvider);
    final colors = context.colors;

    Future<void> tap() async {
      HapticFeedback.selectionClick();
      final finished = await ref.read(tasbeehProvider.notifier).tap();
      if (finished) HapticFeedback.mediumImpact();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tasbeehTitle),
        actions: [
          IconButton(
            tooltip: l10n.tasbeehReset,
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: () => ref.read(tasbeehProvider.notifier).reset(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              segments: [
                for (final target in targets)
                  ButtonSegment(
                    value: target,
                    label: Text(
                      target == 0 ? l10n.tasbeehOpenEnded : '$target',
                    ),
                  ),
              ],
              selected: {state.target},
              onSelectionChanged: (s) =>
                  ref.read(tasbeehProvider.notifier).setTarget(s.first),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Material(
                color: colors.green.withValues(alpha: 0.10),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: tap,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: CircularProgressIndicator(
                          value: state.target > 0 ? state.progress : null,
                          strokeWidth: 6,
                          color: state.roundDone ? colors.success : colors.green,
                          backgroundColor: colors.green.withValues(alpha: 0.15),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${state.count}',
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          if (state.target > 0)
                            Text(
                              l10n.tasbeehOf(state.target),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          if (state.roundDone)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                l10n.tasbeehRoundDone,
                                style: TextStyle(
                                  color: colors.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                l10n.tasbeehTotal(state.total),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
