import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/quran_reading.dart';
import '../domain/quran_repository.dart';

/// [QuranRepository] backed by the local Drift (SQLite) database.
class DriftQuranRepository implements QuranRepository {
  DriftQuranRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Stream<List<QuranReading>> watchReadings() {
    final query = _db.select(_db.quranReadings)
      ..where((r) => r.deletedAt.isNull())
      ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          QuranReading(
            id: row.id,
            day: parseDayKey(row.day),
            fromPage: row.fromPage,
            toPage: row.toPage,
            createdAt: row.createdAt.toLocal(),
          ),
      ],
    );
  }

  @override
  Future<void> add(QuranReading reading) async {
    final now = _clock().toUtc();
    await _db
        .into(_db.quranReadings)
        .insert(
          QuranReadingsCompanion.insert(
            id: reading.id,
            day: dayKey(reading.day),
            fromPage: reading.fromPage,
            toPage: reading.toPage,
            createdAt: reading.createdAt.toUtc(),
            updatedAt: now,
          ),
        );
  }

  @override
  Future<void> delete(String id) {
    final now = _clock().toUtc();
    return (_db.update(_db.quranReadings)..where((r) => r.id.equals(id))).write(
      QuranReadingsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }
}
