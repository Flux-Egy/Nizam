import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/study.dart';

/// Subjects, study sessions and exams in the local database.
class StudyRepository {
  StudyRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  // ── Subjects ────────────────────────────────────────────────────────────

  Stream<List<Subject>> watchSubjects() {
    final query = _db.select(_db.subjects)
      ..where((s) => s.deletedAt.isNull())
      ..orderBy([
        (s) => OrderingTerm.asc(s.sortOrder),
        (s) => OrderingTerm.asc(s.createdAt),
      ]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Subject(
            id: r.id,
            name: r.name,
            colorValue: r.colorValue,
            weeklyGoalMinutes: r.weeklyGoalMinutes,
            isArchived: r.isArchived,
            sortOrder: r.sortOrder,
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> saveSubject(Subject subject) async {
    final row = SubjectsCompanion(
      id: Value(subject.id),
      createdAt: Value(subject.createdAt.toUtc()),
      updatedAt: Value(_now()),
      isDirty: const Value(true),
      name: Value(subject.name),
      colorValue: Value(subject.colorValue),
      weeklyGoalMinutes: Value(subject.weeklyGoalMinutes),
      isArchived: Value(subject.isArchived),
      sortOrder: Value(subject.sortOrder),
    );
    await _db
        .into(_db.subjects)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  /// Removes the subject and its sessions (as tombstones, for sync).
  Future<void> deleteSubject(String id) async {
    final now = _now();
    await _db.transaction(() async {
      await (_db.update(_db.subjects)..where((s) => s.id.equals(id))).write(
        SubjectsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
      await (_db.update(_db.studySessions)
            ..where((s) => s.subjectId.equals(id) & s.deletedAt.isNull()))
          .write(
            StudySessionsCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
              isDirty: const Value(true),
            ),
          );
    });
  }

  // ── Sessions ────────────────────────────────────────────────────────────

  Stream<List<StudySession>> watchSessions({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.studySessions)
      ..where((s) => s.deletedAt.isNull() & s.day.isBiggerOrEqualValue(from))
      ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          StudySession(
            id: r.id,
            subjectId: r.subjectId,
            day: parseDayKey(r.day),
            startedAt: r.startedAt.toLocal(),
            minutes: r.minutes,
            note: r.note,
          ),
      ],
    );
  }

  Future<void> addSession(StudySession session) async {
    final now = _now();
    await _db
        .into(_db.studySessions)
        .insert(
          StudySessionsCompanion.insert(
            id: session.id,
            createdAt: now,
            updatedAt: now,
            subjectId: session.subjectId,
            day: dayKey(session.day),
            startedAt: session.startedAt.toUtc(),
            minutes: session.minutes,
            note: Value(session.note),
          ),
        );
  }

  Future<void> deleteSession(String id) {
    final now = _now();
    return (_db.update(_db.studySessions)..where((s) => s.id.equals(id)))
        .write(
          StudySessionsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
  }

  // ── Exams ───────────────────────────────────────────────────────────────

  /// Exams on or after [from], soonest first.
  Stream<List<Exam>> watchExams({required DateTime from}) {
    final key = dayKey(from);
    final query = _db.select(_db.exams)
      ..where((e) => e.deletedAt.isNull() & e.date.isBiggerOrEqualValue(key))
      ..orderBy([(e) => OrderingTerm.asc(e.date)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Exam(
            id: r.id,
            title: r.title,
            date: parseDayKey(r.date),
            subjectId: r.subjectId,
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> saveExam(Exam exam) async {
    final row = ExamsCompanion(
      id: Value(exam.id),
      createdAt: Value(exam.createdAt.toUtc()),
      updatedAt: Value(_now()),
      isDirty: const Value(true),
      title: Value(exam.title),
      date: Value(dayKey(exam.date)),
      subjectId: Value(exam.subjectId),
    );
    await _db
        .into(_db.exams)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  Future<void> deleteExam(String id) {
    final now = _now();
    return (_db.update(_db.exams)..where((e) => e.id.equals(id))).write(
      ExamsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }
}
