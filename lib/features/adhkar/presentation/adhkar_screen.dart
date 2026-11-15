import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../l10n/l10n.dart';
import '../data/adhkar_content.dart';
import '../domain/dhikr.dart';
import 'adhkar_providers.dart';

/// One adhkar collection. Tap a dhikr to count a repetition; finishing them
/// all logs the collection for today.
class AdhkarScreen extends ConsumerWidget {
  const AdhkarScreen({super.key, required this.category});

  final AdhkarCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final list = bundledAdhkar[category]!;
    final counts =
        ref.watch(adhkarCountsProvider)[category] ??
        List.filled(list.length, 0);
    final doneToday = ref.watch(adhkarDoneTodayProvider).contains(category);
    final finished = [
      for (var i = 0; i < list.length; i++) counts[i] >= list[i].count,
    ].where((done) => done).length;

    Future<void> tap(int index) async {
      final messenger = ScaffoldMessenger.of(context);
      HapticFeedback.selectionClick();
      final completed = await ref
          .read(adhkarCountsProvider.notifier)
          .tap(category, index);
      if (completed) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.adhkarCompleted)));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(category.label(l10n)),
        actions: [
          IconButton(
            tooltip: l10n.adhkarRestart,
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: () =>
                ref.read(adhkarCountsProvider.notifier).reset(category),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: finished / list.length,
            minHeight: 4,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: list.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              doneToday
                  ? l10n.adhkarDoneToday
                  : l10n.adhkarProgress(finished, list.length),
              style: theme.textTheme.labelLarge?.copyWith(
                color: doneToday
                    ? context.colors.success
                    : theme.colorScheme.onSurfaceVariant,
              ),
            );
          }
          final i = index - 1;
          return _DhikrCard(
            dhikr: list[i],
            count: counts[i],
            onTap: () => tap(i),
          );
        },
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({
    required this.dhikr,
    required this.count,
    required this.onTap,
  });

  final Dhikr dhikr;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = count >= dhikr.count;
    final virtue = dhikr.virtue(context.languageCode);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: done ? 0.6 : 1,
      child: AppCard(
        onTap: done ? null : onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Adhkar are always Arabic, also in the English UI.
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                dhikr.text,
                textAlign: TextAlign.center,
                // The Quran typeface: it has the ayah-end ornament (۝) and
                // reads like the printed adhkar books.
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: 'Amiri Quran',
                  fontSize: 21,
                  height: 2,
                ),
              ),
            ),
            if (virtue != null) ...[
              const SizedBox(height: 8),
              Text(
                virtue,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    dhikr.source,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Semantics(
                  label: l10n.adhkarCountLabel(count, dhikr.count),
                  child: ProgressRing(
                    progress: count / dhikr.count,
                    color: done ? context.colors.success : scheme.primary,
                    trackColor: scheme.surfaceContainerHighest,
                    size: 48,
                    strokeWidth: 4,
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            color: context.colors.success,
                          )
                        : Text(
                            '$count/${dhikr.count}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
