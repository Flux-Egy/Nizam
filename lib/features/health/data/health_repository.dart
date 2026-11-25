import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/activity.dart';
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

  /// The days on or after [since] that already have a bedtime or wake
  /// time (a one-off read, for the health sync).
  Future<Set<String>> daysWithSleep({required DateTime since}) async {
    final rows =
        await (_db.select(_db.dayLogs)..where(
              (d) =>
                  d.deletedAt.isNull() &
                  d.day.isBiggerOrEqualValue(dayKey(since)) &
                  (d.bedtimeMinutes.isNotNull() | d.wakeMinutes.isNotNull()),
            ))
            .get();
    return {for (final r in rows) r.day};
  }

  /// One day's check-in, or null (a one-off read).
  Future<DayLog?> dayLog(DateTime day) async {
    final r =
        await (_db.select(_db.dayLogs)
              ..where((d) => d.deletedAt.isNull() & d.day.equals(dayKey(day))))
            .getSingleOrNull();
    if (r == null) return null;
    return DayLog(
      day: parseDayKey(r.day),
      waterGlasses: r.waterGlasses,
      bedtimeMinutes: r.bedtimeMinutes,
      wakeMinutes: r.wakeMinutes,
      sleepQuality: r.sleepQuality,
      mood: r.mood,
      energy: r.energy,
      note: r.note,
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
            carbsGrams: r.carbsGrams,
            fatGrams: r.fatGrams,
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
            carbsGrams: Value(meal.carbsGrams),
            fatGrams: Value(meal.fatGrams),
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

  // ── Activities ─────────────────────────────────────────────────────────

  Stream<List<Activity>> watchActivities({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.activities)
      ..where((a) => a.deletedAt.isNull() & a.day.isBiggerOrEqualValue(from))
      ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Activity(
            id: r.id,
            day: parseDayKey(r.day),
            type: r.type,
            minutes: r.minutes,
            distanceKm: r.distanceKm,
            calories: r.calories,
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> addActivity(Activity activity) async {
    await _db
        .into(_db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: activity.id,
            createdAt: activity.createdAt.toUtc(),
            updatedAt: _now(),
            day: dayKey(activity.day),
            type: activity.type,
            minutes: activity.minutes,
            distanceKm: Value(activity.distanceKm),
            calories: Value(activity.calories),
          ),
        );
  }

  Future<void> deleteActivity(String id) {
    final now = _now();
    return (_db.update(_db.activities)..where((a) => a.id.equals(id))).write(
      ActivitiesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }

  // ── Weight ─────────────────────────────────────────────────────────────

  /// Every weigh-in, oldest first.
  Stream<List<WeightEntry>> watchWeights() {
    final query = _db.select(_db.weightLogs)
      ..where((w) => w.deletedAt.isNull())
      ..orderBy([(w) => OrderingTerm.asc(w.day)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          WeightEntry(day: parseDayKey(r.day), weightKg: r.weightKg),
      ],
    );
  }

  /// The days that have a weigh-in (a one-off read, for the health sync).
  Future<Set<String>> weighInDays() async {
    final rows = await (_db.select(
      _db.weightLogs,
    )..where((w) => w.deletedAt.isNull())).get();
    return {for (final r in rows) r.day};
  }

  /// Records [kg] for [day], replacing an earlier weigh-in that day.
  Future<void> logWeight(DateTime day, double kg) async {
    final now = _now();
    final key = dayKey(day);
    final row = WeightLogsCompanion(
      id: Value(key),
      day: Value(key),
      weightKg: Value(kg),
      createdAt: Value(now),
      updatedAt: Value(now),
      deletedAt: const Value(null),
      isDirty: const Value(true),
    );
    await _db
        .into(_db.weightLogs)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  // ── Body measurements ────────────────────────────────────────────────────

  /// Every measurement entry, oldest first.
  Stream<List<Measurement>> watchMeasurements() {
    final query = _db.select(_db.measurements)
      ..where((m) => m.deletedAt.isNull())
      ..orderBy([(m) => OrderingTerm.asc(m.day)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Measurement(
            day: parseDayKey(r.day),
            waistCm: r.waistCm,
            chestCm: r.chestCm,
            hipsCm: r.hipsCm,
            armCm: r.armCm,
          ),
      ],
    );
  }

  /// Records [measurement] for its day, replacing any earlier entry that day.
  Future<void> logMeasurement(Measurement measurement) async {
    final now = _now();
    final key = dayKey(measurement.day);
    final row = MeasurementsCompanion(
      id: Value(key),
      day: Value(key),
      waistCm: Value(measurement.waistCm),
      chestCm: Value(measurement.chestCm),
      hipsCm: Value(measurement.hipsCm),
      armCm: Value(measurement.armCm),
      createdAt: Value(now),
      updatedAt: Value(now),
      deletedAt: const Value(null),
      isDirty: const Value(true),
    );
    await _db
        .into(_db.measurements)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  /// Soft-deletes the measurements of [day].
  Future<void> deleteMeasurement(DateTime day) async {
    final now = _now();
    await (_db.update(
      _db.measurements,
    )..where((m) => m.id.equals(dayKey(day)))).write(
      MeasurementsCompanion(updatedAt: Value(now), deletedAt: Value(now)),
    );
  }

  // ── Steps and watch data ───────────────────────────────────────────────

  /// Health days on or after [since], by day key.
  Stream<Map<String, HealthDay>> watchHealthDays({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.healthDays)
      ..where((h) => h.deletedAt.isNull() & h.day.isBiggerOrEqualValue(from));
    return query.watch().map(
      (rows) => {
        for (final r in rows)
          r.day: HealthDay(
            day: parseDayKey(r.day),
            steps: r.steps,
            distanceM: r.distanceM,
            activeKcal: r.activeKcal,
            avgHr: r.avgHr,
            restingHr: r.restingHr,
            source: r.source,
          ),
      },
    );
  }

  Future<HealthDay?> healthDay(DateTime day) async {
    final r =
        await (_db.select(_db.healthDays)
              ..where((h) => h.id.equals(dayKey(day)) & h.deletedAt.isNull()))
            .getSingleOrNull();
    if (r == null) return null;
    return HealthDay(
      day: parseDayKey(r.day),
      steps: r.steps,
      distanceM: r.distanceM,
      activeKcal: r.activeKcal,
      avgHr: r.avgHr,
      restingHr: r.restingHr,
      source: r.source,
    );
  }

  /// Writes one day (one row per day: a later sync replaces it).
  Future<void> saveHealthDay(HealthDay day) async {
    final now = _now();
    final row = HealthDaysCompanion(
      id: Value(day.key),
      day: Value(day.key),
      createdAt: Value(now),
      updatedAt: Value(now),
      deletedAt: const Value(null),
      isDirty: const Value(true),
      steps: Value(day.steps),
      distanceM: Value(day.distanceM),
      activeKcal: Value(day.activeKcal),
      avgHr: Value(day.avgHr),
      restingHr: Value(day.restingHr),
      source: Value(day.source),
    );
    await _db
        .into(_db.healthDays)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }
}
