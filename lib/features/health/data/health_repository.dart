import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/health.dart';

/// The daily check-in (water, sleep, mood) and meals.
class HealthRepository {
  HealthRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  /// Check-ins on or after [since], by day key.
  Stream<Map<String, DayLog>> watchDayLogs({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.dayLogs)
      ..where((d) => d.deletedAt.isNull() & d.day.isBiggerOrEqualValue(from));
    return query.watch().map(
      (rows) => {
        for (final r in rows)
          r.day: DayLog(
            day: parseDayKey(r.day),
            waterGlasses: r.waterGlasses,
            bedtimeMinutes: r.bedtimeMinutes,
            wakeMinutes: r.wakeMinutes,
            sleepQuality: r.sleepQuality,
            mood: r.mood,
            energy: r.energy,
            note: r.note,
          ),
      },
    );
  }

  Future<void> saveDayLog(DayLog log) async {
    final now = _now();
    final row = DayLogsCompanion(
      id: Value(log.key),
      day: Value(log.key),
      createdAt: Value(now),
      updatedAt: Value(now),
      deletedAt: const Value(null),
      isDirty: const Value(true),
      waterGlasses: Value(log.waterGlasses),
      bedtimeMinutes: Value(log.bedtimeMinutes),
      wakeMinutes: Value(log.wakeMinutes),
      sleepQuality: Value(log.sleepQuality),
      mood: Value(log.mood),
      energy: Value(log.energy),
      note: Value(log.note),
    );
    await _db
        .into(_db.dayLogs)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  Stream<List<Meal>> watchMeals({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.meals)
      ..where((m) => m.deletedAt.isNull() & m.day.isBiggerOrEqualValue(from))
      ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Meal(
            id: r.id,
            day: parseDayKey(r.day),
            name: r.name,
            type: r.mealType,
            calories: r.calories,
            proteinGrams: r.proteinGrams,
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> addMeal(Meal meal) async {
    final now = _now();
    await _db
        .into(_db.meals)
        .insert(
          MealsCompanion.insert(
            id: meal.id,
            createdAt: meal.createdAt.toUtc(),
            updatedAt: now,
            day: dayKey(meal.day),
            name: meal.name,
            mealType: meal.type,
            calories: Value(meal.calories),
            proteinGrams: Value(meal.proteinGrams),
          ),
        );
  }

  Future<void> deleteMeal(String id) {
    final now = _now();
    return (_db.update(_db.meals)..where((m) => m.id.equals(id))).write(
      MealsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }
}
