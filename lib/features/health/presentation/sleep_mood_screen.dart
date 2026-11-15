import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/date_formatting.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/mini_bars.dart';
import '../../../core/widgets/rating_picker.dart';
import '../../../l10n/l10n.dart';
import 'health_providers.dart';

/// Today's check-in: last night's sleep, mood and energy, plus the week.
class SleepMoodScreen extends ConsumerWidget {
  const SleepMoodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final log = ref.watch(todayLogProvider);
    final logs = ref.watch(dayLogsProvider).value ?? const {};
    final today = ref.watch(todayProvider);
    final actions = ref.read(healthActionsProvider);
    final hours = log.sleepHours;

    String time(int? minutes) => minutes == null
        ? '—'
        : DateFormat.jm(l10n.localeName).format(
            DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60),
          );

    Future<int?> pick(int? current, int fallback) async {
      final value = current ?? fallback;
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: value ~/ 60, minute: value % 60),
      );
      return picked == null ? null : picked.hour * 60 + picked.minute;
    }

    final week = [for (var i = 6; i >= 0; i--) addDays(today, -i)];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sleepMoodTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.lastNightSleep,
                  icon: Icons.bedtime_rounded,
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final v = await pick(log.bedtimeMinutes, 23 * 60);
                          if (v != null) {
                            await actions.updateToday(
                              (l) => l.copyWith(bedtimeMinutes: () => v),
                            );
                          }
                        },
                        child: Text('${l10n.bedtime}: ${time(log.bedtimeMinutes)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final v = await pick(log.wakeMinutes, 7 * 60);
                          if (v != null) {
                            await actions.updateToday(
                              (l) => l.copyWith(wakeMinutes: () => v),
                            );
                          }
                        },
                        child: Text('${l10n.wakeTime}: ${time(log.wakeMinutes)}'),
                      ),
                    ),
                  ],
                ),
                if (hours != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.sleptHours(hours.toStringAsFixed(1)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: hours >= 7
                          ? context.colors.success
                          : context.colors.orange,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(l10n.sleepQuality, style: theme.textTheme.titleSmall),
                RatingPicker(
                  value: log.sleepQuality,
                  onChanged: (v) => actions.updateToday(
                    (l) => l.copyWith(sleepQuality: () => v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.howAreYou,
                  icon: Icons.mood_rounded,
                ),
                Text(l10n.mood, style: theme.textTheme.titleSmall),
                RatingPicker(
                  value: log.mood,
                  onChanged: (v) =>
                      actions.updateToday((l) => l.copyWith(mood: () => v)),
                ),
                const SizedBox(height: 8),
                Text(l10n.energy, style: theme.textTheme.titleSmall),
                RatingPicker(
                  value: log.energy,
                  onChanged: (v) =>
                      actions.updateToday((l) => l.copyWith(energy: () => v)),
                ),
                const SizedBox(height: 8),
                _NoteField(
                  initial: log.note,
                  onSaved: (text) =>
                      actions.updateToday((l) => l.copyWith(note: text)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.prayerWeekTitle,
                  icon: Icons.insights_rounded,
                ),
                Text(l10n.sleepHoursChart, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                MiniBars(
                  values: [
                    for (final d in week) logs[dayKey(d)]?.sleepHours ?? 0,
                  ],
                  maxValue: 10,
                  color: context.colors.purple,
                  labels: [
                    for (final d in week)
                      shortWeekday(d, l10n.localeName),
                  ],
                ),
                const SizedBox(height: 12),
                Text(l10n.moodChart, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                MiniBars(
                  values: [for (final d in week) logs[dayKey(d)]?.mood ?? 0],
                  maxValue: 5,
                  color: context.colors.amber,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A free-text note, saved when the field loses focus or on done.
class _NoteField extends StatefulWidget {
  const _NoteField({required this.initial, required this.onSaved});

  final String initial;
  final ValueChanged<String> onSaved;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_controller.text != widget.initial) widget.onSaved(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (focused) {
        if (!focused) _save();
      },
      child: TextField(
        controller: _controller,
        minLines: 1,
        maxLines: 4,
        decoration: InputDecoration(hintText: context.l10n.dayNoteHint),
        onSubmitted: (_) => _save(),
      ),
    );
  }
}
