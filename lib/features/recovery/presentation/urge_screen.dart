import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/recovery.dart';
import 'recovery_labels.dart';
import 'recovery_providers.dart';

/// The "I am having an urge right now" path.
///
/// The moment is logged the instant this screen opens, before anything is
/// typed: the most important record is that it happened at 1:40 AM, not what
/// he thought about it. Everything after that is optional and skippable.
class UrgeScreen extends ConsumerStatefulWidget {
  const UrgeScreen({super.key});

  @override
  ConsumerState<UrgeScreen> createState() => _UrgeScreenState();
}

class _UrgeScreenState extends ConsumerState<UrgeScreen> {
  static const int _roundSeconds = 90;

  String? _eventId;
  RecoveryTrigger? _trigger;
  RecoveryIntensity _intensity = RecoveryIntensity.medium;
  RecoveryPlanItem? _action;
  int _step = 0;
  int _secondsLeft = _roundSeconds;
  int _rounds = 1;
  Timer? _timer;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _log();
  }

  Future<void> _log() async {
    final id = await ref.read(recoveryRepositoryProvider).startUrge();
    if (!mounted) return;
    setState(() => _eventId = id);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startRound() {
    _timer?.cancel();
    setState(() {
      _step = 1;
      _secondsLeft = _roundSeconds;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        timer.cancel();
        HapticFeedback.lightImpact();
        setState(() => _step = 2);
      }
    });
  }

  Future<void> _pickTrigger(RecoveryTrigger? trigger) async {
    setState(() => _trigger = trigger);
    final id = _eventId;
    if (id != null) {
      await ref.read(recoveryRepositoryProvider).setUrgeTrigger(id, trigger);
    }
    if (mounted) _startRound();
  }

  Future<void> _pickAction(RecoveryPlanItem? action) async {
    _timer?.cancel();
    setState(() {
      _action = action;
      _step = 3;
    });
    if (action != null) {
      // Counted as used now; "it helped" is added if he says he got through.
      await ref
          .read(recoveryRepositoryProvider)
          .markActionUsed(action.id);
    }
  }

  Future<void> _finish(RecoveryOutcome outcome) async {
    if (_busy) return;
    setState(() => _busy = true);
    final repo = ref.read(recoveryRepositoryProvider);
    final id = _eventId;
    if (id != null) {
      await repo.closeUrge(
        id,
        outcome: outcome,
        actionTaken: _action?.label ?? '',
      );
    }
    final action = _action;
    if (action != null && outcome == RecoveryOutcome.passed) {
      await repo.markActionUsed(action.id, helped: true, countUse: false);
    }
    // The risky hour may have just moved.
    await ref.read(recoveryReminderControllerProvider).resync();
    if (!mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            outcome == RecoveryOutcome.passed
                ? l10n.recoveryUrgeLogged
                : l10n.recoverySlipLogged,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reasons = ref.watch(recoveryReasonsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recoveryUrgeTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: switch (_step) {
            0 => _TriggerStep(
              key: const ValueKey(0),
              intensity: _intensity,
              trigger: _trigger,
              onIntensity: (value) => setState(() => _intensity = value),
              onTrigger: _pickTrigger,
              onSkip: () => _pickTrigger(null),
            ),
            1 => _BreatheStep(
              key: ValueKey('breathe$_rounds'),
              secondsLeft: _secondsLeft,
              total: _roundSeconds,
              reason: reasons.isEmpty ? null : reasons.first.label,
              onDone: () {
                _timer?.cancel();
                setState(() => _step = 2);
              },
            ),
            2 => _ActionStep(
              key: ValueKey('action$_rounds'),
              onPick: _pickAction,
              onSkip: () => _pickAction(null),
            ),
            _ => _OutcomeStep(
              key: const ValueKey(3),
              onPassed: () => _finish(RecoveryOutcome.passed),
              onStillThere: () {
                setState(() => _rounds++);
                _startRound();
              },
              onSlipped: () => _finish(RecoveryOutcome.slipped),
            ),
          },
        ),
      ),
    );
  }
}

class _StepBody extends StatelessWidget {
  const _StepBody({required this.title, required this.child, this.hint});

  final String title;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Text(
          title,
          style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (hint != null) ...[
          const SizedBox(height: 6),
          Text(hint!, style: text.bodyMedium),
        ],
        const SizedBox(height: 18),
        child,
      ],
    );
  }
}

class _TriggerStep extends StatelessWidget {
  const _TriggerStep({
    super.key,
    required this.intensity,
    required this.trigger,
    required this.onIntensity,
    required this.onTrigger,
    required this.onSkip,
  });

  final RecoveryIntensity intensity;
  final RecoveryTrigger? trigger;
  final ValueChanged<RecoveryIntensity> onIntensity;
  final ValueChanged<RecoveryTrigger?> onTrigger;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return _StepBody(
      title: l10n.recoveryTriggerQuestion,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.recoveryIntensityQuestion, style: text.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final value in RecoveryIntensity.values)
                ChoiceChip(
                  label: Text(intensityLabel(l10n, value)),
                  selected: intensity == value,
                  onSelected: (_) => onIntensity(value),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in RecoveryTrigger.values)
                ActionChip(
                  label: Text(triggerLabel(l10n, value)),
                  onPressed: () => onTrigger(value),
                ),
            ],
          ),
          const SizedBox(height: 24),
          TextButton(onPressed: onSkip, child: Text(l10n.recoveryTriggerSkip)),
        ],
      ),
    );
  }
}

class _BreatheStep extends StatelessWidget {
  const _BreatheStep({
    super.key,
    required this.secondsLeft,
    required this.total,
    required this.reason,
    required this.onDone,
  });

  final int secondsLeft;
  final int total;
  final String? reason;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final progress = total == 0 ? 0.0 : (total - secondsLeft) / total;
    return _StepBody(
      title: l10n.recoveryBreatheTitle,
      hint: l10n.recoveryBreatheHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      backgroundColor: colors.blue.withValues(alpha: 0.15),
                    ),
                  ),
                  Text(
                    '$secondsLeft',
                    style: text.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (reason != null) ...[
            const SizedBox(height: 20),
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.recoveryRememberThis, style: text.labelMedium),
                  const SizedBox(height: 4),
                  Text(reason!, style: text.titleMedium),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.tonal(
            onPressed: onDone,
            child: Text(l10n.recoveryBreatheDone),
          ),
        ],
      ),
    );
  }
}

class _ActionStep extends ConsumerWidget {
  const _ActionStep({super.key, required this.onPick, required this.onSkip});

  final ValueChanged<RecoveryPlanItem?> onPick;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final actions = ref.watch(recoveryActionsProvider);
    return _StepBody(
      title: l10n.recoveryPickAction,
      hint: l10n.recoveryActionsHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final action in actions)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                onTap: () => onPick(action),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.play_circle_outline_rounded,
                      color: colors.green,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(actionLabel(l10n, action.label))),
                    if (action.timesHelped > 0)
                      Text(
                        l10n.recoveryHelpedTimes(action.timesHelped),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          TextButton(onPressed: onSkip, child: Text(l10n.recoveryTriggerSkip)),
        ],
      ),
    );
  }
}

class _OutcomeStep extends StatelessWidget {
  const _OutcomeStep({
    super.key,
    required this.onPassed,
    required this.onStillThere,
    required this.onSlipped,
  });

  final VoidCallback onPassed;
  final VoidCallback onStillThere;
  final VoidCallback onSlipped;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return _StepBody(
      title: l10n.recoveryHowIsIt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: onPassed,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.recoveryPassed),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: onStillThere,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.recoveryStillThere),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: onSlipped,
            style: TextButton.styleFrom(foregroundColor: colors.slate),
            child: Text(l10n.recoverySlipped),
          ),
        ],
      ),
    );
  }
}
