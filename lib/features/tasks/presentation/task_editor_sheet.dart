import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/weekday_selector.dart';
import '../../../l10n/l10n.dart';
import '../domain/task.dart';
import 'task_labels.dart';
import 'task_providers.dart';

/// Opens the bottom sheet for creating a task or editing [task].
///
/// For a new task, [initialTitle] and [initialDueDay] pre-fill the form.
Future<void> showTaskEditor(
  BuildContext context, {
  Task? task,
  String initialTitle = '',
  DateTime? initialDueDay,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => TaskEditorSheet(
      task: task,
      initialTitle: initialTitle,
      initialDueDay: initialDueDay,
    ),
  );
}

class TaskEditorSheet extends ConsumerStatefulWidget {
  const TaskEditorSheet({
    super.key,
    this.task,
    this.initialTitle = '',
    this.initialDueDay,
  });

  final Task? task;
  final String initialTitle;
  final DateTime? initialDueDay;

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _notes;
  final TextEditingController _newSubtask = TextEditingController();

  DateTime? _dueDay;
  TimeOfDay? _dueTime;
  late TaskPriority _priority;
  late TaskCategory _category;
  late bool _isUrgent;
  late bool _isImportant;
  late RecurrenceType _recurrence;
  late Set<int> _weekdays;
  int? _reminder;
  late List<Subtask> _subtasks;
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title ?? widget.initialTitle);
    _notes = TextEditingController(text: task?.notes ?? '');
    _dueDay = task?.dueDay ?? widget.initialDueDay;
    _dueTime = (task != null && task.hasDueTime)
        ? TimeOfDay.fromDateTime(task.dueAt!)
        : null;
    _priority = task?.priority ?? TaskPriority.none;
    _category = task?.category ?? TaskCategory.personal;
    _isUrgent = task?.isUrgent ?? false;
    _isImportant = task?.isImportant ?? false;
    _recurrence = task?.recurrence ?? RecurrenceType.none;
    _weekdays = {...?task?.recurrenceWeekdays};
    _reminder = task?.reminderMinutesBefore;
    _subtasks = [...?task?.subtasks];
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _newSubtask.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDay ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 5),
    );
    if (picked != null) setState(() => _dueDay = dateOnly(picked));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? TimeOfDay.now(),
    );
    if (picked == null) return;
    setState(() {
      _dueTime = picked;
      // A time needs a day; default to today.
      _dueDay ??= ref.read(todayProvider);
    });
  }

  void _clearDate() => setState(() {
    _dueDay = null;
    _dueTime = null;
    _reminder = null;
  });

  void _addSubtask() {
    final title = _newSubtask.text.trim();
    if (title.isEmpty) return;
    setState(() {
      _subtasks.add(
        Subtask(id: newId(), title: title, sortOrder: _subtasks.length),
      );
      _newSubtask.clear();
    });
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty || _saving) return;
    setState(() => _saving = true);
    _addSubtask(); // Keep a subtask that was typed but not confirmed.

    final controller = ref.read(taskControllerProvider);
    final base = widget.task ?? await controller.draft();
    final day = _dueDay;
    final time = _dueTime;
    final dueAt = day == null
        ? null
        : DateTime(
            day.year,
            day.month,
            day.day,
            time?.hour ?? 0,
            time?.minute ?? 0,
          );

    await controller.save(
      base.copyWith(
        title: title,
        notes: _notes.text.trim(),
        dueAt: dueAt,
        hasDueTime: dueAt != null && time != null,
        priority: _priority,
        category: _category,
        isUrgent: _isUrgent,
        isImportant: _isImportant,
        recurrence: _recurrence,
        recurrenceWeekdays: _recurrence == RecurrenceType.weekdays
            ? _weekdays
            : const {},
        reminderMinutesBefore: dueAt == null ? null : _reminder,
        subtasks: _subtasks,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final task = widget.task;
    if (task == null) return;
    await ref.read(taskControllerProvider).delete(task);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final hasDate = _dueDay != null;

    return Padding(
      // Lift the sheet above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isEditing ? l10n.editTask : l10n.newTask,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (_isEditing)
                  IconButton(
                    tooltip: l10n.delete,
                    onPressed: _delete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.error,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              autofocus: !_isEditing && widget.initialTitle.isEmpty,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.taskTitleHint),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.taskNotesHint,
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 16),

            // ── When ──────────────────────────────────────────────────────
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                InputChip(
                  avatar: const Icon(Icons.event_rounded, size: 18),
                  label: Text(
                    hasDate ? formatDay(l10n, _dueDay!, today) : l10n.addDate,
                  ),
                  selected: hasDate,
                  showCheckmark: false,
                  onPressed: _pickDate,
                  onDeleted: hasDate ? _clearDate : null,
                ),
                InputChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(
                    _dueTime == null
                        ? l10n.addTime
                        : formatTime(
                            l10n,
                            DateTime(
                              2024,
                              1,
                              1,
                              _dueTime!.hour,
                              _dueTime!.minute,
                            ),
                          ),
                  ),
                  selected: _dueTime != null,
                  showCheckmark: false,
                  onPressed: _pickTime,
                  onDeleted: _dueTime == null
                      ? null
                      : () => setState(() => _dueTime = null),
                ),
                if (!hasDate) ...[
                  ActionChip(
                    label: Text(l10n.today),
                    onPressed: () => setState(() => _dueDay = today),
                  ),
                  ActionChip(
                    label: Text(l10n.tomorrow),
                    onPressed: () =>
                        setState(() => _dueDay = addDays(today, 1)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),

            // ── Priority ──────────────────────────────────────────────────
            _Label(l10n.priority),
            SegmentedButton<TaskPriority>(
              showSelectedIcon: false,
              segments: [
                for (final priority in TaskPriority.values)
                  ButtonSegment(
                    value: priority,
                    label: Text(priority.label(l10n)),
                  ),
              ],
              selected: {_priority},
              onSelectionChanged: (value) =>
                  setState(() => _priority = value.first),
            ),
            const SizedBox(height: 18),

            // ── Category ──────────────────────────────────────────────────
            _Label(l10n.category),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in TaskCategory.values)
                  ChoiceChip(
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: category.color(context),
                    ),
                    label: Text(category.label(l10n)),
                    showCheckmark: false,
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // ── Eisenhower flags ──────────────────────────────────────────
            _Label(l10n.matrixSection),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  avatar: const Icon(Icons.bolt_rounded, size: 18),
                  label: Text(l10n.urgent),
                  showCheckmark: false,
                  selected: _isUrgent,
                  onSelected: (value) => setState(() => _isUrgent = value),
                ),
                FilterChip(
                  avatar: const Icon(Icons.star_rounded, size: 18),
                  label: Text(l10n.important),
                  showCheckmark: false,
                  selected: _isImportant,
                  onSelected: (value) => setState(() => _isImportant = value),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // ── Repeat & reminder ─────────────────────────────────────────
            DropdownButtonFormField<RecurrenceType>(
              initialValue: _recurrence,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.repeat,
                prefixIcon: const Icon(Icons.repeat_rounded),
              ),
              items: [
                for (final type in RecurrenceType.values)
                  DropdownMenuItem(value: type, child: Text(type.label(l10n))),
              ],
              onChanged: (value) =>
                  setState(() => _recurrence = value ?? _recurrence),
            ),
            if (_recurrence == RecurrenceType.weekdays) ...[
              const SizedBox(height: 14),
              WeekdaySelector(
                selected: _weekdays,
                onChanged: (value) => setState(() => _weekdays = value),
              ),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              // Rebuild the field when the date is cleared so it shows
              // "no reminder" again.
              key: ValueKey('reminder-$hasDate-$_reminder'),
              initialValue: hasDate ? _reminder : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.reminder,
                prefixIcon: const Icon(Icons.notifications_none_rounded),
              ),
              items: [
                for (final minutes in <int?>[null, ...reminderOptions])
                  DropdownMenuItem(
                    value: minutes,
                    child: Text(reminderLabel(l10n, minutes)),
                  ),
              ],
              // Reminders need a due date to count back from.
              onChanged: hasDate
                  ? (value) => setState(() => _reminder = value)
                  : null,
            ),
            if (!hasDate)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.reminderNeedsDate,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 18),

            // ── Subtasks ──────────────────────────────────────────────────
            _Label(l10n.subtasks),
            for (final (index, subtask) in _subtasks.indexed)
              Row(
                children: [
                  Checkbox(
                    value: subtask.isDone,
                    onChanged: (value) => setState(
                      () => _subtasks[index] = subtask.copyWith(
                        isDone: value ?? false,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      subtask.title,
                      style: subtask.isDone
                          ? TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: scheme.onSurfaceVariant,
                            )
                          : null,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => setState(() => _subtasks.removeAt(index)),
                  ),
                ],
              ),
            TextField(
              controller: _newSubtask,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: l10n.addSubtaskHint,
                prefixIcon: const Icon(Icons.add_rounded),
              ),
              onSubmitted: (_) => _addSubtask(),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _title.text.trim().isEmpty || _saving ? null : _save,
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
