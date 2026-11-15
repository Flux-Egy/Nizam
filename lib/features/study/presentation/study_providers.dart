import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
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
