import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/diary.dart';

class DiaryRepository {
  DiaryRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Every entry: pinned first, then newest first.
  Stream<List<DiaryEntry>> watchEntries() {
    final query = _db.select(_db.diaryEntries)
      ..where((e) => e.deletedAt.isNull())
      ..orderBy([
        (e) => OrderingTerm.desc(e.pinned),
        (e) => OrderingTerm.desc(e.day),
        (e) => OrderingTerm.desc(e.createdAt),
      ]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          DiaryEntry(
            id: r.id,
            day: parseDayKey(r.day),
            title: r.title,
            body: r.body,
            mood: r.mood,
            pinned: r.pinned,
            createdAt: r.createdAt.toLocal(),
            updatedAt: r.updatedAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> save(DiaryEntry entry) async {
    final row = DiaryEntriesCompanion(
      id: Value(entry.id),
      createdAt: Value(entry.createdAt.toUtc()),
      updatedAt: Value(_clock().toUtc()),
      isDirty: const Value(true),
      day: Value(dayKey(entry.day)),
      title: Value(entry.title),
      body: Value(entry.body),
      mood: Value(entry.mood),
      pinned: Value(entry.pinned),
    );
    await _db
        .into(_db.diaryEntries)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  Future<void> delete(String id) {
    final now = _clock().toUtc();
    return (_db.update(_db.diaryEntries)..where((e) => e.id.equals(id))).write(
      DiaryEntriesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }
}
