import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/hijri.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import 'hijri_labels.dart';

/// Today's hijri date and the next Islamic occasion, on the worship tab.
class HijriCard extends ConsumerWidget {
  const HijriCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final hijri = hijriOf(today);
    final (occasion, occasionDay) = nextOccasion(today);
    final days = daysBetween(today, occasionDay);

    return AppCard(
      onTap: () => context.push(AppRoutes.hijri),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.hijriTitle,
            icon: Icons.nightlight_round,
          ),
          const SizedBox(height: 6),
          Text(
            '${hijri.day} ${hijri.month.hijriMonthName(l10n)} ${hijri.year}',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            days == 0
                ? l10n.hijriOccasionToday(occasion.label(l10n))
                : l10n.hijriNextOccasion(occasion.label(l10n), days),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (isWhiteDay(hijri)) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.brightness_2_outlined,
                  size: 16,
                  color: context.colors.amber,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.hijriWhiteDayToday,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: context.colors.amber,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
