import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/weekday_selector.dart';
import '../../../l10n/l10n.dart';
import '../domain/habit.dart';
import '../domain/habit_suggestions.dart';
import 'habit_providers.dart';
import 'habit_visuals.dart';

/// Opens the bottom sheet for creating a habit or editing [habit].
Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => HabitEditorSheet(habit: habit),
  );
}

class HabitEditorSheet extends ConsumerStatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  ConsumerState<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends ConsumerState<HabitEditorSheet> {
  late final TextEditingController _name;
  late HabitKind _kind;
  late String _iconKey;
  late int _colorValue;
  late HabitFrequency _frequency;
  late Set<int> _weekdays;
  late int _timesPerWeek;
  int? _reminderMinutes;
  bool _saving = false;

  bool get _isEditing => widget.habit != null;

  bool get _isValid =>
      _name.text.trim().isNotEmpty &&
      // "Specific days" needs at least one day picked.
      (_kind == HabitKind.bad ||
          _frequency != HabitFrequency.specificDays ||
          _weekdays.isNotEmpty);

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _name = TextEditingController(text: habit?.name ?? '');
    _kind = habit?.kind ?? HabitKind.good;
    _iconKey = habit?.iconKey ?? 'star';
    _colorValue = habit?.colorValue ?? habitColors.first;
    _frequency = habit?.frequency ?? HabitFrequency.daily;
    _weekdays = {...?habit?.weekdays};
    _timesPerWeek = habit?.timesPerWeek ?? 3;
    _reminderMinutes = habit?.reminderMinutes;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _applySuggestion(HabitSuggestion suggestion) {
    setState(() {
      _name.text = suggestion.name(context.languageCode);
      _kind = suggestion.kind;
      _iconKey = suggestion.iconKey;
      _colorValue = suggestion.colorValue;
      _frequency = suggestion.frequency;
      _timesPerWeek = suggestion.timesPerWeek;
      _reminderMinutes = suggestion.reminderMinutes;
    });
  }

  Future<void> _pickReminder() async {
    final current = _reminderMinutes ?? 20 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked != null) {
      setState(() => _reminderMinutes = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _save() async {
    if (!_isValid || _saving) return;
    setState(() => _saving = true);
    final controller = ref.read(habitControllerProvider);
    final base = widget.habit ?? await controller.draft();
    await controller.save(
      base.copyWith(
        name: _name.text.trim(),
        kind: _kind,
        iconKey: _iconKey,
        colorValue: _colorValue,
        frequency: _frequency,
        weekdays: _frequency == HabitFrequency.specificDays
            ? _weekdays
            : const {},
        timesPerWeek: _timesPerWeek,
        reminderMinutes: _reminderMinutes,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = context.colors.readable(Color(_colorValue));
    final isGood = _kind == HabitKind.good;
    final suggestions = complementarySuggestions(
      (ref.watch(habitsProvider).value ?? const <Habit>[]).map(
        (h) => h.iconKey,
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? l10n.editHabit : l10n.newHabit,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            // ── One-tap suggestions (new habits only) ─────────────────────
            if (!_isEditing) ...[
              _Label(l10n.suggestions),
              // Habits the user already has are skipped; ones that go with
              // them come first.
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: suggestions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final suggestion = suggestions[index];
                    return ActionChip(
                      avatar: Icon(
                        habitIcon(suggestion.iconKey),
                        size: 18,
                        color: Color(suggestion.colorValue),
                      ),
                      label: Text(suggestion.name(context.languageCode)),
                      onPressed: () => _applySuggestion(suggestion),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.habitNameHint,
                prefixIcon: Icon(habitIcon(_iconKey), color: color),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // ── Build it or quit it ───────────────────────────────────────
            SegmentedButton<HabitKind>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: HabitKind.good,
                  icon: const Icon(Icons.trending_up_rounded),
                  label: Text(l10n.habitKindGood),
                ),
                ButtonSegment(
                  value: HabitKind.bad,
                  icon: const Icon(Icons.block_rounded),
                  label: Text(l10n.habitKindBad),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (value) =>
                  setState(() => _kind = value.first),
            ),
            const SizedBox(height: 18),

            // ── Frequency (good habits only) ──────────────────────────────
            if (isGood) ...[
              _Label(l10n.frequency),
              SegmentedButton<HabitFrequency>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: HabitFrequency.daily,
                    label: Text(l10n.frequencyDaily),
                  ),
                  ButtonSegment(
                    value: HabitFrequency.specificDays,
                    label: Text(l10n.frequencySpecificDays),
                  ),
                  ButtonSegment(
                    value: HabitFrequency.timesPerWeek,
                    label: Text(l10n.frequencyTimesPerWeek),
                  ),
                ],
                selected: {_frequency},
                onSelectionChanged: (value) =>
                    setState(() => _frequency = value.first),
              ),
              if (_frequency == HabitFrequency.specificDays) ...[
                const SizedBox(height: 14),
                WeekdaySelector(
                  selected: _weekdays,
                  onChanged: (value) => setState(() => _weekdays = value),
                ),
              ],
              if (_frequency == HabitFrequency.timesPerWeek) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Slider(
                        value: _timesPerWeek.toDouble(),
                        min: 1,
                        max: 7,
                        divisions: 6,
                        label: '$_timesPerWeek',
                        onChanged: (value) =>
                            setState(() => _timesPerWeek = value.round()),
                      ),
                    ),
                    Text(
                      l10n.timesPerWeek(_timesPerWeek),
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
            ],

            // ── Icon ──────────────────────────────────────────────────────
            _Label(l10n.icon),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in habitIcons.entries)
                  InkResponse(
                    onTap: () => setState(() => _iconKey = entry.key),
                    radius: 26,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: entry.key == _iconKey
                            ? color.withValues(alpha: 0.2)
                            : scheme.surfaceContainerHighest.withValues(
                                alpha: 0.5,
                              ),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: entry.key == _iconKey
                              ? color
                              : scheme.surface.withValues(alpha: 0),
                          width: 1.8,
                        ),
                      ),
                      child: Icon(
                        entry.value,
                        size: 22,
                        color: entry.key == _iconKey
                            ? color
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // ── Colour ────────────────────────────────────────────────────
            _Label(l10n.color),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final value in habitColors)
                  InkResponse(
                    onTap: () => setState(() => _colorValue = value),
                    radius: 22,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(value),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: value == _colorValue
                              ? scheme.onSurface
                              : scheme.surface.withValues(alpha: 0),
                          width: 2.5,
                        ),
                      ),
                      child: value == _colorValue
                          ? Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: context.colors.onFill(Color(value)),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Reminder ──────────────────────────────────────────────────
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.notifications_none_rounded),
              title: Text(l10n.dailyReminder),
              subtitle: _reminderMinutes == null
                  ? null
                  : Text(formatMinutesOfDay(l10n, _reminderMinutes!)),
              value: _reminderMinutes != null,
              onChanged: (enabled) {
                if (enabled) {
                  _pickReminder();
                } else {
                  setState(() => _reminderMinutes = null);
                }
              },
            ),
            if (_reminderMinutes != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _pickReminder,
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text(l10n.changeTime),
                ),
              ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _isValid && !_saving ? _save : null,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
