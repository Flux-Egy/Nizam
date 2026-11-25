import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/timetable.dart';

/// Timetable entries: one recurring class or section per row.
class TimetableRepository {
  TimetableRepository(this._db);
  final AppDatabase _db;

  Stream<List<TimetableEntry>> watchEntries() =>
      (_db.select(_db.timetableEntries)..orderBy([
            (t) => OrderingTerm.asc(t.weekday),
            (t) => OrderingTerm.asc(t.startMinutes),
          ]))
          .watch()
          .map(
            (rows) => rows
                .where((r) => r.deletedAt == null)
                .map(
                  (r) => TimetableEntry(
                    id: r.id,
                    subjectId: r.subjectId,
                    title: r.title,
                    weekday: r.weekday,
                    startMinutes: r.startMinutes,
                    endMinutes: r.endMinutes,
                    location: r.location,
                    reminderMinutesBefore: r.reminderMinutesBefore,
                    createdAt: r.createdAt,
                  ),
                )
                .toList(),
          );

  Future<void> upsertEntry(TimetableEntry e) {
    final now = DateTime.now();
    return _db
        .into(_db.timetableEntries)
        .insertOnConflictUpdate(
          TimetableEntriesCompanion(
            id: Value(e.id),
            subjectId: Value(e.subjectId),
            title: Value(e.title),
            weekday: Value(e.weekday),
            startMinutes: Value(e.startMinutes),
            endMinutes: Value(e.endMinutes),
            location: Value(e.location),
            reminderMinutesBefore: Value(e.reminderMinutesBefore),
            createdAt: Value(e.createdAt),
            updatedAt: Value(now),
          ),
        );
  }

  Future<TimetableEntry> createEntry({
    required String title,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String? subjectId,
    String location = '',
    int reminderMinutesBefore = 10,
  }) async {
    final e = TimetableEntry(
      id: const Uuid().v4(),
      title: title,
      subjectId: subjectId,
      weekday: weekday,
      startMinutes: startMinutes,
      endMinutes: endMinutes,
      location: location,
      reminderMinutesBefore: reminderMinutesBefore,
      createdAt: DateTime.now(),
    );
    await upsertEntry(e);
    return e;
  }

  Future<void> deleteEntry(String id) =>
      (_db.update(_db.timetableEntries)..where((t) => t.id.equals(id))).write(
        TimetableEntriesCompanion(
          updatedAt: Value(DateTime.now()),
          deletedAt: Value(DateTime.now()),
        ),
      );
}

/// Subject notes: a small searchable lesson bank.
class NotesRepository {
  NotesRepository(this._db);
  final AppDatabase _db;

  Stream<List<SubjectNote>> watchNotes() =>
      (_db.select(
        _db.subjectNotes,
      )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch().map(
        (rows) => rows
            .where((r) => r.deletedAt == null)
            .map(
              (r) => SubjectNote(
                id: r.id,
                subjectId: r.subjectId,
                title: r.title,
                body: r.body,
                createdAt: r.createdAt,
              ),
            )
            .toList(),
      );

  Future<void> upsertNote(SubjectNote n) {
    final now = DateTime.now();
    return _db
        .into(_db.subjectNotes)
        .insertOnConflictUpdate(
          SubjectNotesCompanion(
            id: Value(n.id),
            subjectId: Value(n.subjectId),
            title: Value(n.title),
            body: Value(n.body),
            createdAt: Value(n.createdAt),
            updatedAt: Value(now),
          ),
        );
  }

  Future<SubjectNote> createNote({
    required String title,
    String body = '',
    String? subjectId,
  }) async {
    final n = SubjectNote(
      id: const Uuid().v4(),
      title: title,
      body: body,
      subjectId: subjectId,
      createdAt: DateTime.now(),
    );
    await upsertNote(n);
    return n;
  }

  Future<void> deleteNote(String id) =>
      (_db.update(_db.subjectNotes)..where((t) => t.id.equals(id))).write(
        SubjectNotesCompanion(
          updatedAt: Value(DateTime.now()),
          deletedAt: Value(DateTime.now()),
        ),
      );
}
