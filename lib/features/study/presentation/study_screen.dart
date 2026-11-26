import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/date_formatting.dart';

import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/mini_bars.dart';
import '../../../l10n/l10n.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../domain/study.dart';
import '../../growth/presentation/growth_providers.dart';
import '../../growth/presentation/widgets/revision_card.dart';
import 'best_study_time_card.dart';
import 'flashcards_card.dart';
import 'study_extras_card.dart';
import 'study_providers.dart';
import 'study_sheets.dart';

/// Study: time per subject, the week's progress, exams and the focus timer.
class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stats = ref.watch(studyStatsProvider);
    final subjects = ref.watch(activeSubjectsProvider);
    final exams = ref.watch(upcomingExamsProvider).value ?? const <Exam>[];
    final sessions =
        ref.watch(studySessionsProvider).value ?? const <StudySession>[];
    final today = ref.watch(todayProvider);
    String duration(int minutes) =>
        remainingLabel(l10n, Duration(minutes: minutes));
    final names = {for (final s in subjects) s.id: s};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.studyTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => subjects.isEmpty
            ? showSubjectEditor(context)
            : context.push(AppRoutes.focus),
        icon: Icon(subjects.isEmpty ? Icons.add_rounded : Icons.timer_rounded),
        label: Text(subjects.isEmpty ? l10n.addSubject : l10n.startFocus),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _Figure(
                      value: duration(stats.minutesToday),
                      label: l10n.today,
                    ),
                    _Figure(
                      value: duration(stats.minutesThisWeek),
                      label: l10n.thisWeek,
                    ),
                    _Figure(
                      value:
                          '${ref.watch(streaksProvider)[StreakKind.study]!.current}',
                      label: l10n.studyStreak,
                      color: context.colors.streak,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                MiniBars(
                  values: stats.lastSevenDays,
                  color: scheme.primary,
                  labels: [
                    for (var i = 6; i >= 0; i--)
                      shortWeekday(addDays(today, -i), l10n.localeName),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: subjects.isEmpty
                        ? null
                        : () => showStudyLogSheet(context),
                    icon: const Icon(Icons.edit_note_rounded),
                    label: Text(l10n.logStudyTime),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.subjects,
                  icon: Icons.school_rounded,
                  actionLabel: l10n.add,
                  onAction: () => showSubjectEditor(context),
                ),
                if (subjects.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.subjectsEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final subject in subjects)
                  _SubjectRow(
                    subject: subject,
                    minutes: stats.weekBySubject[subject.id] ?? 0,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const BestStudyTimeCard(),
          const SizedBox(height: 14),
          const RevisionCard(),
          const SizedBox(height: 14),
          const FlashcardsCard(),
          const SizedBox(height: 14),
          const StudyExtrasCard(),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.exams,
                  icon: Icons.event_note_rounded,
                  actionLabel: l10n.add,
                  onAction: () => showExamEditor(context),
                ),
                if (exams.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.examsEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final exam in exams)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        '${daysBetween(today, exam.date)}',
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(exam.title),
                    subtitle: Text(
                      '${DateFormat.MMMEd(l10n.localeName).format(exam.date)}'
                      ' · ${l10n.examIn(daysBetween(today, exam.date))}',
                    ),
                    trailing: IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        await ref
                            .read(studyRepositoryProvider)
                            .deleteExam(exam.id);
                        await resyncStudyReminders(ref);
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: l10n.history, icon: Icons.history_rounded),
                if (sessions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.studyNoSessions,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final session in sessions.take(15))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.circle,
                      size: 14,
                      color: context.colors.readable(
                        Color(
                          names[session.subjectId]?.colorValue ?? 0xFF78909C,
                        ),
                      ),
                    ),
                    title: Text(names[session.subjectId]?.name ?? '—'),
                    subtitle: Text(
                      '${DateFormat.MMMEd(l10n.localeName).format(session.day)}'
                      ' · ${duration(session.minutes)}',
                    ),
                    trailing: IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => ref
                          .read(studyRepositoryProvider)
                          .deleteSession(session.id),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.subject, required this.minutes});

  final Subject subject;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = context.colors.readable(Color(subject.colorValue));
    final goal = subject.weeklyGoalMinutes;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => showSubjectEditor(context, subject: subject),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 8, bottom: 8, end: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 12, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    subject.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  goal > 0
                      ? l10n.minutesOfGoal(minutes, goal)
                      : l10n.minutesShort(minutes),
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
            if (goal > 0) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (minutes / goal).clamp(0, 1).toDouble(),
                  color: color,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  minHeight: 6,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
