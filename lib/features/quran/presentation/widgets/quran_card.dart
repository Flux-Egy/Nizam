import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/settings_controller.dart';
import '../../domain/quran_index.dart';
import '../quran_log_sheet.dart';
import '../quran_providers.dart';

/// The daily Quran wird on the worship tab: today's pages against the goal
/// and where to continue reading.
class QuranCard extends ConsumerWidget {
  const QuranCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.languageCode;
    final goal = ref.watch(settingsProvider.select((s) => s.quranDailyPages));
    final progress = ref.watch(quranProgressProvider);
    final page = progress.nextPage;
    final reached = goal > 0 && progress.pagesToday >= goal;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      onTap: () => context.push(AppRoutes.quran),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.quranTitle,
            icon: Icons.menu_book_rounded,
            actionLabel: l10n.seeAll,
            onAction: () => context.push(AppRoutes.quran),
          ),
          Text(
            goal == 0
                ? l10n.quranNoGoal
                : l10n.quranTodayProgress(progress.pagesToday, goal),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: reached ? context.colors.success : null,
            ),
          ),
          if (goal > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (progress.pagesToday / goal).clamp(0, 1).toDouble(),
                minHeight: 8,
                color: reached ? context.colors.success : scheme.primary,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            l10n.quranContinueFrom(
              surahOfPage(page).name(language),
              juzOfPage(page),
              page,
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.mushafPage(page)),
                icon: const Icon(Icons.auto_stories_rounded),
                label: Text(l10n.openMushaf),
              ),
              FilledButton.tonalIcon(
                onPressed: () => showQuranLogSheet(context),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.quranLogAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
