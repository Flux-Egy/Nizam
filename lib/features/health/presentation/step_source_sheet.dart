import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'health_providers.dart';

/// Picks where steps come from: Health Connect (the phone and smartwatch
/// apps) or the phone's own step sensor.
Future<void> showStepSourceSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const _StepSourceSheet(),
    );

class _StepSourceSheet extends ConsumerStatefulWidget {
  const _StepSourceSheet();

  @override
  ConsumerState<_StepSourceSheet> createState() => _StepSourceSheetState();
}

class _StepSourceSheetState extends ConsumerState<_StepSourceSheet> {
  bool _busy = false;

  Future<void> _run(Future<ConnectProblem> Function() action) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final problem = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    final message = switch (problem) {
      ConnectProblem.none => l10n.stepsConnected,
      ConnectProblem.notInstalled => l10n.healthConnectMissing,
      ConnectProblem.updateRequired => l10n.healthConnectUpdate,
      ConnectProblem.denied => l10n.healthPermissionDenied,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (problem == ConnectProblem.none) {
      navigator.pop();
    } else if (problem == ConnectProblem.notInstalled ||
        problem == ConnectProblem.updateRequired) {
      await ref.read(stepSourceActionsProvider).openHealthConnect();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final actions = ref.read(stepSourceActionsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.connectStepsTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _Option(
            icon: Icons.watch_rounded,
            title: l10n.sourceHealthConnect,
            body: l10n.sourceHealthConnectBody,
            recommended: l10n.recommended,
            onTap: _busy ? null : () => _run(actions.connectHealthConnect),
          ),
          const SizedBox(height: 10),
          _Option(
            icon: Icons.phone_android_rounded,
            title: l10n.sourceSensor,
            body: l10n.sourceSensorBody,
            onTap: _busy ? null : () => _run(actions.useSensor),
          ),
          if (_busy) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.healthPrivacyNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.recommended,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? recommended;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (recommended != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              recommended!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(body, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
