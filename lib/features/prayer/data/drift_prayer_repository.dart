import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/prayer.dart';
import '../domain/prayer_repository.dart';

/// [PrayerRepository] backed by the local Drift (SQLite) database.
class DriftPrayerRepository implements PrayerRepository {
  DriftPrayerRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Stream<PrayerHistory> watchHistory({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.prayerLogs)
      ..where(
        (p) => p.deletedAt.isNull() & p.day.isBiggerOrEqualValue(from),
      );
    return query.watch().map((rows) {
      final history = <String, Map<Prayer, PrayerRecord>>{};
      for (final row in rows) {
        history.putIfAbsent(row.day, () => {})[row.prayer] = PrayerRecord(
          status: row.status,
          inCongregation: row.inCongregation,
        );
      }
      return history;
    });
  }

  @override
  Future<void> setRecord(
    DateTime day,
    Prayer prayer,
    PrayerRecord? record,
  ) async {
    final now = _clock().toUtc();
    final key = dayKey(day);
    // Deterministic id, as for habit logs: one row per prayer per day.
    final id = '${prayer.name}_$key';

    if (record == null) {
      await (_db.update(_db.prayerLogs)..where((p) => p.id.equals(id))).write(
        PrayerLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
      return;
    }

    final row = PrayerLogsCompanion(
      id: Value(id),
      day: Value(key),
      prayer: Value(prayer),
      status: Value(record.status),
      inCongregation: Value(record.inCongregation),
      createdAt: Value(now),
      updatedAt: Value(now),
      deletedAt: const Value(null),
      isDirty: const Value(true),
    );
    await _db
        .into(_db.prayerLogs)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }
}
