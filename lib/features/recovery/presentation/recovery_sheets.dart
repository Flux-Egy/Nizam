import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/recovery.dart';
import 'recovery_providers.dart';

/// Asks for one line and saves it as a reason ("why I stopped") or a
/// replacement action.
Future<void> showRecoveryPlanEditor(
  BuildContext context, {
  required RecoveryPlanKind kind,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PlanEditorSheet(kind: kind),
  );
}

class _PlanEditorSheet extends ConsumerStatefulWidget {
  const _PlanEditorSheet({required this.kind});

  final RecoveryPlanKind kind;

  @override
  ConsumerState<_PlanEditorSheet> createState() => _PlanEditorSheetState();
}

class _PlanEditorSheetState extends ConsumerState<_PlanEditorSheet> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _saving) return;
    setState(() => _saving = true);
    await ref
        .read(recoveryRepositoryProvider)
        .addPlanItem(widget.kind, text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReason = widget.kind == RecoveryPlanKind.reason;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isReason ? l10n.recoveryAddReason : l10n.recoveryAddAction,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (isReason) ...[
            const SizedBox(height: 6),
            Text(l10n.recoveryReasonsHint),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              hintText: isReason ? l10n.recoveryAddReason : l10n.recoveryAddAction,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.recoveryCancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(l10n.recoverySave),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The section's own settings: the daily risky-hour nudge.
///
/// Kept here rather than in the main settings page so the recovery feature
/// owns its own switches and nothing else has to know about it.
Future<void> showRecoverySettings(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => const _RecoverySettingsSheet(),
  );
}

class _RecoverySettingsSheet extends ConsumerWidget {
  const _RecoverySettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: Text(l10n.recoveryNightReminder),
            subtitle: Text(l10n.recoveryNightReminderHint),
            value: settings.recoveryNightReminder,
            onChanged: (enabled) async {
              await ref
                  .read(settingsProvider.notifier)
                  .change((s) => s.copyWith(recoveryNightReminder: enabled));
              await ref.read(recoveryReminderControllerProvider).resync();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
