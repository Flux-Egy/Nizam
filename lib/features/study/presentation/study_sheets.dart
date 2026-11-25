import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../../habits/presentation/habit_visuals.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../domain/study.dart';
import 'study_providers.dart';

Future<void> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(child: child),
      ),
    );

/// Create a subject, or edit [subject].
Future<void> showSubjectEditor(BuildContext context, {Subject? subject}) =>
    _sheet(context, _SubjectEditor(subject: subject));

/// Add an exam.
Future<void> showExamEditor(BuildContext context) =>
    _sheet(context, const _ExamEditor());

/// Log study time by hand (without the timer).
Future<void> showStudyLogSheet(BuildContext context) =>
    _sheet(context, const _StudyLog());

class _SubjectEditor extends ConsumerStatefulWidget {
  const _SubjectEditor({this.subject});

  final Subject? subject;

  @override
  ConsumerState<_SubjectEditor> createState() => _SubjectEditorState();
}

class _SubjectEditorState extends ConsumerState<_SubjectEditor> {
  late final TextEditingController _name = TextEditingController(
    text: widget.subject?.name ?? '',
  );
  late int _color = widget.subject?.colorValue ?? habitColors.first;
  late int _goal = widget.subject?.weeklyGoalMinutes ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final navigator = Navigator.of(context);
    final repo = ref.read(studyRepositoryProvider);
    final existing = widget.subject;
    await repo.saveSubject(
      existing?.copyWith(
            name: name,
            colorValue: _color,
            weeklyGoalMinutes: _goal,
          ) ??
          Subject(
            id: newId(),
            name: name,
            colorValue: _color,
            weeklyGoalMinutes: _goal,
            createdAt: ref.read(clockProvider)(),
            sortOrder: ref.read(activeSubjectsProvider).length,
          ),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final existing = widget.subject;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          existing == null ? l10n.addSubject : l10n.editSubject,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _name,
          autofocus: existing == null,
          decoration: InputDecoration(hintText: l10n.subjectNameHint),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final color in habitColors)
              GestureDetector(
                onTap: () => setState(() => _color = color),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(color),
                  child: _color == color
                      ? Icon(
                          Icons.check_rounded,
                          color: context.colors.onFill(Color(color)),
                        )
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        NumberStepper(
          label: l10n.weeklyGoal,
          value: _goal,
          step: 30,
          max: 60 * 40,
          format: (v) => v == 0
              ? l10n.quranGoalNone
              : remainingLabel(l10n, Duration(minutes: v)),
          onChanged: (v) => setState(() => _goal = v),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            if (existing != null)
              TextButton.icon(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await ref
                      .read(studyRepositoryProvider)
                      .deleteSubject(existing.id);
                  navigator.pop();
                },
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.delete),
              ),
            const Spacer(),
            FilledButton(
              onPressed: _name.text.trim().isEmpty ? null : _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExamEditor extends ConsumerStatefulWidget {
  const _ExamEditor();

  @override
  ConsumerState<_ExamEditor> createState() => _ExamEditorState();
}

class _ExamEditorState extends ConsumerState<_ExamEditor> {
  final TextEditingController _title = TextEditingController();
  DateTime? _date;
  String? _subjectId;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subjects = ref.watch(activeSubjectsProvider);
    final today = ref.watch(todayProvider);
    final date = _date;
    final valid = _title.text.trim().isNotEmpty && date != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.addExam,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _title,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.examTitleHint),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today_rounded),
          label: Text(
            date == null
                ? l10n.addDate
                : DateFormat.yMMMEd(l10n.localeName).format(date),
          ),
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              firstDate: today,
              lastDate: addDays(today, 730),
              initialDate: date ?? addDays(today, 7),
            );
            if (picked != null) setState(() => _date = picked);
          },
        ),
        if (subjects.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in subjects)
                ChoiceChip(
                  label: Text(s.name),
                  selected: _subjectId == s.id,
                  onSelected: (on) =>
                      setState(() => _subjectId = on ? s.id : null),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: !valid
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  await ref
                      .read(studyRepositoryProvider)
                      .saveExam(
                        Exam(
                          id: newId(),
                          title: _title.text.trim(),
                          date: date,
                          subjectId: _subjectId,
                          createdAt: ref.read(clockProvider)(),
                        ),
                      );
                  await resyncStudyReminders(ref);
                  navigator.pop();
                },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _StudyLog extends ConsumerStatefulWidget {
  const _StudyLog();

  @override
  ConsumerState<_StudyLog> createState() => _StudyLogState();
}

class _StudyLogState extends ConsumerState<_StudyLog> {
  String? _subjectId;
  int _minutes = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subjects = ref.watch(activeSubjectsProvider);
    final subjectId =
        _subjectId ?? (subjects.isEmpty ? null : subjects.first.id);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.logStudyTime,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in subjects)
              ChoiceChip(
                label: Text(s.name),
                selected: subjectId == s.id,
                onSelected: (_) => setState(() => _subjectId = s.id),
              ),
          ],
        ),
        const SizedBox(height: 12),
        NumberStepper(
          label: l10n.minutesLabel,
          value: _minutes,
          step: 5,
          min: 5,
          max: 600,
          onChanged: (v) => setState(() => _minutes = v),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: subjectId == null
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  final now = ref.read(clockProvider)();
                  await ref
                      .read(studyRepositoryProvider)
                      .addSession(
                        StudySession(
                          id: newId(),
                          subjectId: subjectId,
                          day: dateOnly(now),
                          startedAt: now.subtract(Duration(minutes: _minutes)),
                          minutes: _minutes,
                        ),
                      );
                  navigator.pop();
                },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
