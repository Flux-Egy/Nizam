import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/notifications/notification_gateway.dart';
import '../../../core/providers.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';

/// Says so when the phone refused a reminder.
///
/// Without this the app looks like it scheduled everything: a reminder that
/// silently failed is the one the user trusts and never gets.
class ReminderHealthCard extends ConsumerWidget {
  const ReminderHealthCard({super.key, required this.onRetry});

  /// Rebuilds every reminder, so a permission granted a moment ago takes
  /// effect without restarting the app.
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final failures = ref.watch(reminderFailuresProvider);
    return ValueListenableBuilder<Map<NotificationChannel, ReminderFailure>>(
      valueListenable: failures,
      builder: (context, byChannel, _) {
        if (byChannel.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.reminderHealthTitle,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.reminderHealthHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                for (final failure in byChannel.values)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.reminderHealthLine(failure.channel.label),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.reminderHealthRetry),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
