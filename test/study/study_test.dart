import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/study/data/study_repository.dart';
import 'package:nizam/features/study/domain/study.dart';
import 'package:nizam/features/study/domain/study_stats.dart';

import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 10);
  final today = DateTime(2026, 1, 14);

  StudySession session(String id, DateTime day, int minutes, {String s = 'm'}) =>
      StudySession(
        id: id,
        subjectId: s,
        day: day,
        startedAt: day.add(const Duration(hours: 9)),
        minutes: minutes,
      );

  test('stats: today, this week, per subject and the streak', () {
    final stats = StudyStats.from([
      session('1', today, 30),
      session('2', today, 20, s: 'p'),
      session('3', DateTime(2026, 1, 13), 60),
      session('4', DateTime(2026, 1, 12), 15),
      // Last week (the week starts on Saturday 10 January).
      session('5', DateTime(2026, 1, 9), 90),
    ], today);
    expect(stats.minutesToday, 50);
    expect(stats.minutesThisWeek, 125);
    expect(stats.weekBySubject, {'m': 105, 'p': 20});
    expect(stats.streak, 3);
    expect(stats.lastSevenDays.last, 50);
    expect(stats.lastSevenDays, hasLength(7));
  });

  group('StudyRepository', () {
    late AppDatabase db;
    late StudyRepository repo;
    setUp(() {
      db = createTestDatabase();
      repo = StudyRepository(db, clock: () => now);
    });
    tearDown(() => db.close());

    test('subjects, sessions and exams round-trip', () async {
      await repo.saveSubject(
        Subject(
          id: 'm',
          name: 'Math',
          colorValue: 0xFF1E88E5,
          weeklyGoalMinutes: 300,
          createdAt: now,
        ),
      );
      await repo.addSession(session('1', today, 45));
      await repo.saveExam(
        Exam(id: 'e', title: 'Final', date: DateTime(2026, 2, 1), createdAt: now),
      );

      expect((await repo.watchSubjects().first).single.weeklyGoalMinutes, 300);
      expect((await repo.watchSessions(since: today).first).single.minutes, 45);
      expect((await repo.watchExams(from: today).first).single.title, 'Final');

      await repo.deleteSubject('m');
      expect(await repo.watchSubjects().first, isEmpty);
      expect(await repo.watchSessions(since: today).first, isEmpty);
    });
  });
}
