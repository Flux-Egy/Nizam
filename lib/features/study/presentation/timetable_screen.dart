import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../domain/timetable.dart';
import 'study_providers.dart';

/// The weekly class timetable: every recurring lesson or section, grouped by
/// day, with an optional reminder before each one.
class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  String _weekday(AppLocalizations l10n, int weekday) =>
      DateFormat.EEEE(l10n.localeName)
          .format(DateTime(2024, 1, weekday)); // 1 Jan 2024 was a Monday.

  String _clock(AppLocalizations l10n, int minutes) =>
      DateFormat.jm(l10n.localeName)
          .format(DateTime(2000, 1, 1, (minutes ~/ 60) % 24, minutes % 60));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entries = ref.watch(timetableEntriesProvider).value ?? const [];
    final subjects = {
      for (final s in ref.watch(activeSubjectsProvider)) s.id: s.name,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.timetableTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editEntry(context, ref, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.timetableAdd),
      ),
      body: entries.isEmpty
          ? EmptyState(
              icon: Icons.calendar_view_week_outlined,
              title: l10n.timetableEmpty,
              message: l10n.timetableEmptyHint,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (var weekday = 1; weekday <= 7; weekday++)
                  ..._daySection(
                    context,
                    ref,
                    l10n,
                    weekday,
                    entries.where((e) => e.weekday == weekday).toList(),
                    subjects,
                  ),
              ],
            ),
    );
  }

  List<Widget> _daySection(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    int weekday,
    List<TimetableEntry> day,
    Map<String, String> subjects,
  ) {
    if (day.isEmpty) return const [];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(
          _weekday(l10n, weekday),
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      for (final e in day)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            onTap: () => _editEntry(context, ref, e),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_clock(l10n, e.startMinutes)} – '
                      '${_clock(l10n, e.endMinutes)}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (e.location.isNotEmpty)
                      Text(
                        e.location,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (e.subjectId != null &&
                          subjects.containsKey(e.subjectId))
                        Text(
                          subjects[e.subjectId]!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                    ],
                  ),
                ),
                if (e.reminderMinutesBefore > 0)
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
    ];
  }

  Future<void> _editEntry(
    BuildContext context,
    WidgetRef ref,
    TimetableEntry? existing,
  ) async {
    final l10n = context.l10n;
    final titleController = TextEditingController(text: existing?.title ?? '');
    final locationController = TextEditingController(
      text: existing?.location ?? '',
    );
    var weekday = existing?.weekday ?? DateTime.saturday;
    var start = TimeOfDay(
      hour: ((existing?.startMinutes ?? 9 * 60) ~/ 60) % 24,
      minute: (existing?.startMinutes ?? 9 * 60) % 60,
    );
    var end = TimeOfDay(
      hour: ((existing?.endMinutes ?? 10 * 60) ~/ 60) % 24,
      minute: (existing?.endMinutes ?? 10 * 60) % 60,
    );
    var reminder = existing?.reminderMinutesBefore ?? 10;
    String? subjectId = existing?.subjectId;
    final subjects = ref.read(activeSubjectsProvider);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 4,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? l10n.timetableAdd : l10n.timetableEdit,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  autofocus: existing == null,
                  decoration: InputDecoration(
                    labelText: l10n.timetableEntryTitle,
                    hintText: l10n.timetableEntryTitleHint,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: l10n.timetableLocation,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.timetableDay,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (var w = 6; w <= 12; w++)
                      ChoiceChip(
                        label: Text(_weekday(l10n, w % 7 == 0 ? 7 : w % 7)),
                        selected: weekday == (w % 7 == 0 ? 7 : w % 7),
                        onSelected: (_) =>
                            setState(() => weekday = w % 7 == 0 ? 7 : w % 7),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: start,
                          );
                          if (picked != null) setState(() => start = picked);
                        },
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text(
                          '${l10n.timetableStart}: ${start.format(context)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: end,
                          );
                          if (picked != null) setState(() => end = picked);
                        },
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text(
                          '${l10n.timetableEnd}: ${end.format(context)}',
                        ),
                      ),
                    ),
                  ],
                ),
                if (subjects.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String?>(
                    initialValue: subjectId,
                    decoration: InputDecoration(
                      labelText: l10n.flashcardsSubject,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.flashcardsNoSubject),
                      ),
                      for (final s in subjects)
                        DropdownMenuItem(value: s.id, child: Text(s.name)),
                    ],
                    onChanged: (value) => setState(() => subjectId = value),
                  ),
                ],
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: reminder,
                  decoration: InputDecoration(
                    labelText: l10n.timetableReminder,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 0,
                      child: Text(l10n.timetableReminderNone),
                    ),
                    for (final m in const [10, 30, 60])
                      DropdownMenuItem(
                        value: m,
                        child: Text(l10n.timetableReminderBefore(m)),
                      ),
                  ],
                  onChanged: (value) => setState(() => reminder = value ?? 0),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    if (existing != null)
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(timetableRepositoryProvider)
                              .deleteEntry(existing.id);
                          await resyncStudyReminders(ref);
                          if (context.mounted) Navigator.pop(context, true);
                        },
                        child: Text(
                          l10n.delete,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        final title = titleController.text.trim();
                        if (title.isEmpty) return;
                        final startMin = start.hour * 60 + start.minute;
                        final endMin = end.hour * 60 + end.minute;
                        if (endMin <= startMin) return;
                        final entry = TimetableEntry(
                          id: existing?.id ?? '',
                          title: title,
                          subjectId: subjectId,
                          weekday: weekday,
                          startMinutes: startMin,
                          endMinutes: endMin,
                          location: locationController.text.trim(),
                          reminderMinutesBefore: reminder,
                          createdAt: existing?.createdAt ?? DateTime.now(),
                        );
                        Navigator.pop(context, true);
                        _save(ref, existing, entry);
                      },
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleController.dispose();
    locationController.dispose();
    if (saved == true) ref.invalidate(timetableEntriesProvider);
  }

  Future<void> _save(
    WidgetRef ref,
    TimetableEntry? existing,
    TimetableEntry entry,
  ) async {
    final repo = ref.read(timetableRepositoryProvider);
    if (existing == null) {
      await repo.createEntry(
        title: entry.title,
        weekday: entry.weekday,
        startMinutes: entry.startMinutes,
        endMinutes: entry.endMinutes,
        subjectId: entry.subjectId,
        location: entry.location,
        reminderMinutesBefore: entry.reminderMinutesBefore,
      );
    } else {
      await repo.upsertEntry(entry);
    }
    await resyncStudyReminders(ref);
  }
}
