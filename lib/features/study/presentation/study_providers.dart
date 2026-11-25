import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../l10n/l10n.dart';
import '../data/study_reminder_scheduler.dart';
import '../data/timetable_repository.dart';
import '../domain/timetable.dart';
import '../data/study_repository.dart';
import '../domain/study.dart';
import '../domain/study_stats.dart';

final studyRepositoryProvider = Provider<StudyRepository>(
  (ref) => StudyRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final subjectsProvider = StreamProvider<List<Subject>>(
  (ref) => ref.watch(studyRepositoryProvider).watchSubjects(),
);

/// Active (not archived) subjects.
final activeSubjectsProvider = Provider<List<Subject>>(
  (ref) => [
    for (final s in ref.watch(subjectsProvider).value ?? const <Subject>[])
      if (!s.isArchived) s,
  ],
);

/// Sessions of the last 8 weeks, newest first.
final studySessionsProvider = StreamProvider<List<StudySession>>((ref) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(studyRepositoryProvider)
      .watchSessions(since: addDays(today, -56));
});

final upcomingExamsProvider = StreamProvider<List<Exam>>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(studyRepositoryProvider).watchExams(from: today);
});

final studyStatsProvider = Provider<StudyStats>((ref) {
  final sessions = ref.watch(studySessionsProvider).value ?? const [];
  return StudyStats.from(sessions, ref.watch(todayProvider));
});

final timetableRepositoryProvider = Provider<TimetableRepository>(
  (ref) => TimetableRepository(ref.watch(appDatabaseProvider)),
);

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(ref.watch(appDatabaseProvider)),
);

final timetableEntriesProvider = StreamProvider<List<TimetableEntry>>(
  (ref) => ref.watch(timetableRepositoryProvider).watchEntries(),
);

final subjectNotesProvider = StreamProvider<List<SubjectNote>>(
  (ref) => ref.watch(notesRepositoryProvider).watchNotes(),
);

final studyReminderSchedulerProvider = Provider<StudyReminderScheduler>(
  (ref) => StudyReminderScheduler(
    ref.watch(notificationGatewayProvider),
    l10n: () => ref.read(l10nProvider),
  ),
);

/// Rebuilds class and exam reminders from the latest rows.
Future<void> resyncStudyReminders(WidgetRef ref) async {
  final scheduler = ref.read(studyReminderSchedulerProvider);
  final now = ref.read(clockProvider)();
  await scheduler.resyncTimetable(
    ref.read(timetableEntriesProvider).value ?? const [],
    now,
  );
  await scheduler.resyncExams(
    ref.read(upcomingExamsProvider).value ?? const [],
    now,
  );
}
