import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/dhikr.dart';
import '../adhkar_providers.dart';

/// The four adhkar collections on the worship tab, each ticked once it has
/// been finished today.
class AdhkarCard extends ConsumerWidget {
  const AdhkarCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final done = ref.watch(adhkarDoneTodayProvider);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.adhkarTitle,
            icon: Icons.auto_awesome_rounded,
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.4,
            children: [
              for (final category in AdhkarCategory.values)
                _Tile(category: category, done: done.contains(category)),
            ],
          ),
          if (done.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.adhkarDoneCount(done.length),
              style: theme.textTheme.labelMedium?.copyWith(
                color: context.colors.success,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.category, required this.done});

  final AdhkarCategory category;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = done ? context.colors.success : scheme.primary;
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(AppRoutes.adhkar(category)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(done ? Icons.check_circle_rounded : category.icon,
                  color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.label(context.l10n),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
