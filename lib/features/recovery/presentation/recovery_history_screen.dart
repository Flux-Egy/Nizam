import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../domain/recovery.dart';
import 'recovery_labels.dart';
import 'recovery_providers.dart';

/// Every logged moment, newest first, grouped by day.
///
/// The wording stays flat on purpose: a slip is a row in a list, not a red
/// cross, and the streak above it simply starts again.
class RecoveryHistoryScreen extends ConsumerWidget {
  const RecoveryHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final events = ref.watch(recoveryEventsProvider).value ?? const <RecoveryEvent>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recoveryHistory),
        actions: [
          IconButton(
            tooltip: l10n.recoveryLogSlip,
            icon: const Icon(Icons.add_alert_outlined),
            onPressed: () => _logSlip(context, ref),
          ),
        ],
      ),
      body: events.isEmpty
          ? EmptyState(
              icon: Icons.history_rounded,
              title: l10n.recoveryHistoryEmpty,
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final previous = index == 0 ? null : events[index - 1];
                final newDay =
                    previous == null ||
                    !isSameDay(previous.at, event.at);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (newDay) _DayHeader(day: event.at),
                    _EventTile(event: event),
                  ],
                );
              },
            ),
    );
  }

  Future<void> _logSlip(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.recoveryLogSlip),
        content: Text(l10n.recoveryStreakRestart),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.recoveryCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.recoverySave),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(recoveryRepositoryProvider).logSlip();
    await ref.read(recoveryReminderControllerProvider).resync();
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = DateTime.now();
    final label = isSameDay(day, today)
        ? l10n.recoveryToday
        : DateFormat.yMMMd(l10n.localeName).format(day);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _EventTile extends ConsumerWidget {
  const _EventTile({required this.event});

  final RecoveryEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final (icon, color) = switch (event) {
      final e when e.countsAsSlip => (Icons.refresh_rounded, colors.orange),
      final e when e.wasResisted => (Icons.check_circle_rounded, colors.green),
      _ => (Icons.bolt_rounded, colors.blue),
    };
    final details = <String>[
      if (event.trigger != null) triggerLabel(l10n, event.trigger!),
      if (event.actionTaken.isNotEmpty) actionLabel(l10n, event.actionTaken),
    ];
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, color: color),
      title: Text(timeLabel(l10n, event.at)),
      subtitle: details.isEmpty ? null : Text(details.join(' · ')),
      trailing: IconButton(
        tooltip: l10n.recoveryDelete,
        icon: const Icon(Icons.close_rounded, size: 18),
        onPressed: () =>
            ref.read(recoveryRepositoryProvider).deleteEvent(event.id),
      ),
    );
  }
}
