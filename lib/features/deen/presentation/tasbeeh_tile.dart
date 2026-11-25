import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../tasbeeh/presentation/tasbeeh_providers.dart';

/// Opens the tasbeeh counter from the worship tab.
class TasbeehTile extends ConsumerWidget {
  const TasbeehTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final total = ref.watch(tasbeehProvider.select((s) => s.total));
    return AppCard(
      onTap: () => context.push(AppRoutes.tasbeeh),
      child: Row(
        children: [
          Icon(Icons.fingerprint_rounded, color: context.colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tasbeehTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (total > 0)
                  Text(
                    l10n.tasbeehTotal(total),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
