import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/usage_stats.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';

/// Today's screen time. Refreshing re-reads the phone's usage stats.
final screenTimeProvider = FutureProvider.autoDispose<ScreenTime>(
  (ref) => UsageStats.readDay(),
);

/// The screen-time card on Health: today's total, the five most-used apps,
/// or a button to grant the phone's "usage access" first.
class ScreenTimeCard extends ConsumerStatefulWidget {
  const ScreenTimeCard({super.key});

  @override
  ConsumerState<ScreenTimeCard> createState() => _ScreenTimeCardState();
}

class _ScreenTimeCardState extends ConsumerState<ScreenTimeCard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from the system settings: re-check the grant.
    if (state == AppLifecycleState.resumed) ref.invalidate(screenTimeProvider);
  }

  String _hours(AppLocalizations l10n, int minutes) {
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return l10n.screenTimeDuration(hours, rest);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final screenTime = ref.watch(screenTimeProvider);

    // While the phone answers (or on a platform without usage stats) show
    // nothing: a spinner here would never stop in tests and adds noise.
    final value = screenTime.value;
    if (value == null) return const SizedBox.shrink();

    return AppCard(
      child: Builder(
        builder: (context) {
          final data = value;
          if (!data.granted) {
            return Row(
              children: [
                Icon(
                  Icons.phone_android_rounded,
                  color: theme.colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.screenTimeTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(l10n.screenTimeGrantHint),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: UsageStats.openSettings,
                  child: Text(l10n.screenTimeGrant),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.phone_android_rounded,
                    color: theme.colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.screenTimeTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.screenTimeToday(_hours(l10n, data.totalMinutes)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (data.topApps.isNotEmpty) ...[
                const SizedBox(height: 10),
                for (final app in data.topApps)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            app.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          _hours(l10n, app.minutes),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
