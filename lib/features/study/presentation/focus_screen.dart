import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/notifications/notification_gateway.dart';
import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/study.dart';
import 'study_providers.dart';

enum _Phase { idle, focus, rest }

/// A Pomodoro-style focus timer. A finished focus block is logged as study
/// time for the chosen subject; stopping early logs what was done.
///
/// The timer runs on wall-clock time, so locking the phone does not pause
/// it, and a notification marks the end of each block.
class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  static const String payload = '/home/study/focus';

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  _Phase _phase = _Phase.idle;
  String? _subjectId;
  DateTime? _startedAt;
  DateTime? _endsAt;
  Timer? _ticker;
  int _blocksDone = 0;

  static final int _notificationId = stableNotificationId('focus-timer');

  DateTime _now() => ref.read(clockProvider)();

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start(_Phase phase) {
    final settings = ref.read(settingsProvider);
    final l10n = context.l10n;
    final minutes = phase == _Phase.focus
        ? settings.focusMinutes
        : settings.breakMinutes;
    final now = _now();
    final ends = now.add(Duration(minutes: minutes));
    setState(() {
      _phase = phase;
      _startedAt = now;
      _endsAt = ends;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    ref
        .read(notificationGatewayProvider)
        .scheduleOnce(
          id: _notificationId,
          channel: NotificationChannel.focus,
          title: phase == _Phase.focus ? l10n.focusDoneTitle : l10n.restDoneTitle,
          body: phase == _Phase.focus ? l10n.focusDoneBody : l10n.restDoneBody,
          when: ends,
          payload: FocusScreen.payload,
        );
  }

  Future<void> _tick() async {
    final ends = _endsAt;
    if (ends == null || !mounted) return;
    if (_now().isBefore(ends)) {
      setState(() {});
      return;
    }
    _ticker?.cancel();
    HapticFeedback.heavyImpact();
    if (_phase == _Phase.focus) {
      await _log(full: true);
      _blocksDone++;
      if (mounted) _start(_Phase.rest);
    } else {
      setState(() => _phase = _Phase.idle);
    }
  }

  /// Saves the focus time spent so far.
  Future<void> _log({required bool full}) async {
    final subjectId = _subjectId;
    final started = _startedAt;
    if (subjectId == null || started == null) return;
    final settings = ref.read(settingsProvider);
    final minutes = full
        ? settings.focusMinutes
        : _now().difference(started).inMinutes;
    if (minutes < 1) return;
    await ref
        .read(studyRepositoryProvider)
        .addSession(
          StudySession(
            id: newId(),
            subjectId: subjectId,
            day: dateOnly(started),
            startedAt: started,
            minutes: minutes,
          ),
        );
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    await ref.read(notificationGatewayProvider).cancel(_notificationId);
    if (_phase == _Phase.focus) await _log(full: false);
    if (mounted) setState(() => _phase = _Phase.idle);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subjects = ref.watch(activeSubjectsProvider);
    final settings = ref.watch(settingsProvider);
    final subjectId =
        _subjectId ?? (subjects.isEmpty ? null : subjects.first.id);
    _subjectId = subjectId;

    final total = Duration(
      minutes: _phase == _Phase.rest
          ? settings.breakMinutes
          : settings.focusMinutes,
    );
    final left = _endsAt == null || _phase == _Phase.idle
        ? total
        : _endsAt!.difference(_now());
    final clamped = left.isNegative ? Duration.zero : left;
    final progress = 1 - clamped.inSeconds / total.inSeconds.clamp(1, 1 << 30);
    final mm = (clamped.inSeconds ~/ 60).toString().padLeft(2, '0');
    final ss = (clamped.inSeconds % 60).toString().padLeft(2, '0');
    final color = _phase == _Phase.rest ? context.colors.green : scheme.primary;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.focusTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (_phase == _Phase.idle)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final s in subjects)
                  ChoiceChip(
                    label: Text(s.name),
                    selected: subjectId == s.id,
                    onSelected: (_) => setState(() => _subjectId = s.id),
                  ),
              ],
            )
          else
            Text(
              subjects.where((s) => s.id == subjectId).firstOrNull?.name ?? '',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          const SizedBox(height: 32),
          Center(
            child: ProgressRing(
              progress: _phase == _Phase.idle ? 0 : progress,
              color: color,
              trackColor: scheme.surfaceContainerHighest,
              size: 240,
              strokeWidth: 14,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '$mm:$ss',
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    switch (_phase) {
                      _Phase.idle => l10n.focusReady,
                      _Phase.focus => l10n.focusRunning,
                      _Phase.rest => l10n.restRunning,
                    },
                    style: theme.textTheme.titleSmall?.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.focusBlocksDone(_blocksDone),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          if (_phase == _Phase.idle)
            FilledButton.icon(
              onPressed: subjectId == null ? null : () => _start(_Phase.focus),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.startFocus),
            )
          else
            OutlinedButton.icon(
              onPressed: _stop,
              icon: const Icon(Icons.stop_rounded),
              label: Text(
                _phase == _Phase.focus ? l10n.stopAndSave : l10n.skipRest,
              ),
            ),
          const SizedBox(height: 16),
          Text(
            l10n.focusHint(settings.focusMinutes, settings.breakMinutes),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
