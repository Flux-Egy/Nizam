import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../l10n/l10n.dart';
import '../../../settings/presentation/settings_controller.dart';
import '../prayer_labels.dart';
import '../prayer_providers.dart';

/// The hero card of the worship tab: the next prayer, its time, and a
/// countdown that ticks every minute.
class NextPrayerCard extends ConsumerStatefulWidget {
  const NextPrayerCard({super.key});

  @override
  ConsumerState<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends ConsumerState<NextPrayerCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Only the "time left" text changes between prayers; redraw it once a
    // minute.
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final next = ref.watch(nextPrayerProvider);
    final location = ref.watch(
      settingsProvider.select((s) => s.prayerLocation),
    );
    if (next == null || location == null) return const SizedBox.shrink();

    final now = ref.watch(clockProvider)();
    final diff = next.time.difference(now);
    final left = diff.isNegative ? Duration.zero : diff;
    final onHero = scheme.onPrimary;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 18),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.place_outlined, size: 18, color: onHero),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(color: onHero),
                ),
              ),
              IconButton(
                tooltip: l10n.prayerSettingsTitle,
                visualDensity: VisualDensity.compact,
                color: onHero,
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => context.push(AppRoutes.prayerSettings),
              ),
            ],
          ),
          Text(
            l10n.nextPrayer,
            style: theme.textTheme.titleSmall?.copyWith(color: onHero),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  prayerName(l10n, next.prayer, next.time),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                DateFormat.jm(l10n.localeName).format(next.time),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: onHero,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.timeLeft(remainingLabel(l10n, left)),
            style: theme.textTheme.titleSmall?.copyWith(
              color: onHero,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
