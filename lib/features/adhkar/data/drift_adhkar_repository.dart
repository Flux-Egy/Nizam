import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/adhkar_repository.dart';
import '../domain/dhikr.dart';

/// [AdhkarRepository] backed by the local Drift (SQLite) database.
class DriftAdhkarRepository implements AdhkarRepository {
  DriftAdhkarRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Stream<AdhkarDone> watchDone({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.adhkarLogs)
      ..where(
        (a) => a.deletedAt.isNull() & a.day.isBiggerOrEqualValue(from),
      );
    return query.watch().map((rows) {
      final done = <String, Set<AdhkarCategory>>{};
      for (final row in rows) {
        done.putIfAbsent(row.day, () => {}).add(row.category);
      }
      return done;
    });
  }

  @override
  Future<void> setDone(
    DateTime day,
    AdhkarCategory category,
    bool done,
  ) async {
    final now = _clock().toUtc();
    final key = dayKey(day);
    // Deterministic id: one row per collection per day.
    final id = '${category.name}_$key';

    if (!done) {
      await (_db.update(_db.adhkarLogs)..where((a) => a.id.equals(id))).write(
        AdhkarLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isDirty: const Value(true),
        ),
      );
      return;
    }

    final row = AdhkarLogsCompanion(
      id: Value(id),
      day: Value(key),
      category: Value(category),
      createdAt: Value(now),
      updatedAt: Value(now),
      deletedAt: const Value(null),
      isDirty: const Value(true),
    );
    await _db
        .into(_db.adhkarLogs)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }
}
