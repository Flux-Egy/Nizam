import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/quran_index.dart';
import '../domain/quran_reading.dart';
import '../../growth/presentation/growth_providers.dart';
import 'quran_log_sheet.dart';
import 'quran_providers.dart';

/// The daily wird in detail: the goal, overall progress and the log.
class QuranScreen extends ConsumerWidget {
  const QuranScreen({super.key});

  /// Daily goals offered, in pages. 20 pages is a juz a day: a khatma a
  /// month.
  static const List<int> goals = [0, 1, 2, 4, 5, 10, 20];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.languageCode;
    final goal = ref.watch(settingsProvider.select((s) => s.quranDailyPages));
    final progress = ref.watch(quranProgressProvider);
    final readings = (ref.watch(quranReadingsProvider).value ?? const [])
        .reversed
        .take(30)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.quranTitle),
        actions: [
          IconButton(
            tooltip: l10n.mushafTitle,
            icon: const Icon(Icons.auto_stories_rounded),
            onPressed: () => context.push(AppRoutes.mushaf),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showQuranLogSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.quranLogAction),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.quranDailyGoal,
                  icon: Icons.flag_rounded,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final pages in goals)
                      ChoiceChip(
                        label: Text(
                          pages == 0 ? l10n.quranGoalNone : '$pages',
                        ),
                        selected: goal == pages,
                        onSelected: (_) => ref
                            .read(settingsProvider.notifier)
                            .setQuranDailyPages(pages),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  goal == 0
                      ? l10n.quranGoalNoneHint
                      : l10n.quranGoalHint(goal, daysPerKhatma(goal)),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.quranKhatmaProgress,
                  icon: Icons.auto_stories_rounded,
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress.khatmaFraction,
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.quranContinueFrom(
                    surahOfPage(progress.nextPage).name(language),
                    juzOfPage(progress.nextPage),
                    progress.nextPage,
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        icon: Icons.workspace_premium_rounded,
                        color: context.colors.gold,
                        value: '${progress.khatmas}',
                        label: l10n.quranKhatmas,
                      ),
                    ),
                    Expanded(
                      child: _Stat(
                        icon: Icons.local_fire_department_rounded,
                        color: context.colors.streak,
                        value: '${ref.watch(streaksProvider)[StreakKind.quran]!.current}',
                        label: l10n.quranStreak,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.history,
                  icon: Icons.history_rounded,
                ),
                if (readings.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.quranNoReadings,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final reading in readings)
                  _ReadingRow(key: ValueKey(reading.id), reading: reading),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReadingRow extends ConsumerWidget {
  const _ReadingRow({super.key, required this.reading});

  final QuranReading reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = context.languageCode;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        l10n.quranRangeSummary(
          surahOfPage(reading.fromPage).name(language),
          reading.fromPage,
          surahOfPage(reading.toPage).name(language),
          reading.toPage,
        ),
      ),
      subtitle: Text(
        '${DateFormat.MMMEd(l10n.localeName).format(reading.day)} · '
        '${l10n.quranPagesCount(reading.pages)}',
      ),
      trailing: IconButton(
        tooltip: l10n.delete,
        icon: const Icon(Icons.delete_outline_rounded),
        onPressed: () => ref.read(quranActionsProvider).delete(reading.id),
      ),
    );
  }
}
