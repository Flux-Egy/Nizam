import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';

/// Shortcuts to the modules that do not have a tab of their own.
class ModulesCard extends StatelessWidget {
  const ModulesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final modules = [
      (
        Icons.view_timeline_rounded,
        l10n.plannerTitle,
        AppRoutes.planner,
        colors.orange,
      ),
      (Icons.school_rounded, l10n.studyTitle, AppRoutes.study, colors.blue),
      (Icons.fitness_center_rounded, l10n.gymTitle, AppRoutes.gym, colors.red),
      (Icons.insights_rounded, l10n.statsTitle, AppRoutes.stats, colors.amber),
      (
        Icons.emoji_events_rounded,
        l10n.achievementsTitle,
        AppRoutes.achievements,
        colors.gold,
      ),
      (
        Icons.calendar_month_rounded,
        l10n.reportTitle,
        AppRoutes.report,
        colors.slate,
      ),
      (
        Icons.auto_stories_rounded,
        l10n.diaryTitle,
        AppRoutes.diary,
        colors.purple,
      ),
      (
        Icons.account_balance_wallet_rounded,
        l10n.moneyTitle,
        AppRoutes.money,
        colors.green,
      ),
      (Icons.favorite_rounded, l10n.lifeTitle, AppRoutes.life, colors.purple),
    ];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: l10n.modulesTitle, icon: Icons.apps_rounded),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              for (final (icon, label, route, color) in modules)
                Material(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.push(route),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, color: color, size: 28),
                          const SizedBox(height: 6),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
