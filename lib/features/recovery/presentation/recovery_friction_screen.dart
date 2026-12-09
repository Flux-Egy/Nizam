import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/recovery.dart';
import 'recovery_labels.dart';
import 'recovery_providers.dart';

/// The one-time steps that put distance between him and the thing: app
/// timers, a filter, grayscale, the phone out of the bedroom, and so on.
///
/// The app cannot block other apps by itself, so this is a checklist with
/// what to switch on and where, not a fake switch that does nothing.
class RecoveryFrictionScreen extends ConsumerWidget {
  const RecoveryFrictionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final done = ref.watch(recoveryStepsProvider).value ?? const <String>{};
    final repo = ref.read(recoveryRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recoveryFriction)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(l10n.recoveryFrictionHint),
          const SizedBox(height: 8),
          Text(
            l10n.recoveryFrictionProgress(done.length, frictionStepKeys.length),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          for (final key in frictionStepKeys)
            CheckboxListTile(
              value: done.contains(key),
              onChanged: (value) => repo.setStepDone(key, value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(stepLabel(l10n, key)),
            ),
        ],
      ),
    );
  }
}
