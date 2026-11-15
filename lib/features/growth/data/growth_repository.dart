import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// Whole-history numbers for streaks, badges and the monthly report.
///
/// These read every row ever logged (not a recent window), which is what
/// lets a 345-day streak count all 345 days.
class GrowthTotals {
  const GrowthTotals({
    this.prayerFullDays = const {},
    this.prayersOnTime = 0,
    this.prayersInCongregation = 0,
    this.studyDays = const {},
    this.studyMinutes = 0,
    this.quranDays = const {},
    this.quranPages = 0,
    this.khatmas = 0,
    this.workoutDays = const {},
    this.workouts = 0,
    this.adhkarFullDays = const {},
    this.tasksDone = 0,
  });

  /// Days on which all five prayers were prayed.
  final Set<String> prayerFullDays;
  final int prayersOnTime;
  final int prayersInCongregation;
  final Set<String> studyDays;
  final int studyMinutes;
  final Set<String> quranDays;
  final int quranPages;
  final int khatmas;
  final Set<String> workoutDays;
  final int workouts;

  /// Days with both the morning and the evening adhkar.
  final Set<String> adhkarFullDays;
  final int tasksDone;
}

/// Aggregates for one stretch of days (a month in the report).
class PeriodTotals {
  const PeriodTotals({
    this.prayersLogged = 0,
    this.prayersPrayed = 0,
    this.prayersOnTime = 0,
    this.quranPages = 0,
    this.studyMinutes = 0,
    this.workouts = 0,
    this.habitCheckIns = 0,
    this.tasksDone = 0,
    this.sleepHours,
    this.mood,
    this.waterGlasses = 0,
  });

  final int prayersLogged;
  final int prayersPrayed;
  final int prayersOnTime;
  final int quranPages;
  final int studyMinutes;
  final int workouts;
  final int habitCheckIns;
  final int tasksDone;

  /// Averages over the days that have them; null without data.
  final double? sleepHours;
  final double? mood;
  final int waterGlasses;
}

class GrowthRepository {
  GrowthRepository(this._db);

  final AppDatabase _db;

  Future<Set<String>> _days(String sql) async => {
    for (final row in await _db.customSelect(sql).get())
      row.read<String>('day'),
  };

  Future<int> _int(String sql, [List<Variable<Object>> vars = const []]) async {
    final row = await _db.customSelect(sql, variables: vars).getSingle();
    return row.read<int?>('n') ?? 0;
  }

  Future<double?> _double(
    String sql, [
    List<Variable<Object>> vars = const [],
  ]) async {
    final row = await _db.customSelect(sql, variables: vars).getSingle();
    return row.read<double?>('n');
  }

  /// Re-reads [GrowthTotals] whenever any table it depends on changes.
  Stream<GrowthTotals> watchTotals() {
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: {
        _db.prayerLogs,
        _db.studySessions,
        _db.quranReadings,
        _db.workouts,
        _db.adhkarLogs,
        _db.tasks,
      },
    );
    return trigger.watch().asyncMap((_) => loadTotals());
  }

  Future<GrowthTotals> loadTotals() async {
    const live = 'deleted_at IS NULL';
    return GrowthTotals(
      prayerFullDays: await _days(
        "SELECT day FROM prayer_logs WHERE $live AND status != 'missed' "
        'GROUP BY day HAVING COUNT(*) >= 5',
      ),
      prayersOnTime: await _int(
        "SELECT COUNT(*) AS n FROM prayer_logs WHERE $live AND status = 'onTime'",
      ),
      prayersInCongregation: await _int(
        'SELECT COUNT(*) AS n FROM prayer_logs '
        "WHERE $live AND in_congregation = 1 AND status != 'missed'",
      ),
      studyDays: await _days(
        'SELECT DISTINCT day FROM study_sessions WHERE $live',
      ),
      studyMinutes: await _int(
        'SELECT SUM(minutes) AS n FROM study_sessions WHERE $live',
      ),
      quranDays: await _days(
        'SELECT DISTINCT day FROM quran_readings WHERE $live',
      ),
      quranPages: await _int(
        'SELECT SUM(to_page - from_page + 1) AS n FROM quran_readings '
        'WHERE $live',
      ),
      khatmas: await _int(
        'SELECT COUNT(*) AS n FROM quran_readings WHERE $live AND to_page = 604',
      ),
      workoutDays: await _days(
        'SELECT DISTINCT day FROM workouts WHERE $live',
      ),
      workouts: await _int('SELECT COUNT(*) AS n FROM workouts WHERE $live'),
      adhkarFullDays: await _days(
        'SELECT day FROM adhkar_logs WHERE $live '
        "AND category IN ('morning', 'evening') "
        'GROUP BY day HAVING COUNT(DISTINCT category) = 2',
      ),
      tasksDone: await _int(
        'SELECT COUNT(*) AS n FROM tasks '
        'WHERE $live AND completed_at IS NOT NULL',
      ),
    );
  }

  /// Totals for the days from [from] to [to] (inclusive day keys), plus
  /// [fromUtc]/[toUtc] instants for the tasks completed in that range.
  Future<PeriodTotals> period({
    required String from,
    required String to,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) async {
    const live = 'deleted_at IS NULL';
    const inRange = 'day >= ? AND day <= ?';
    final range = [Variable<Object>(from), Variable<Object>(to)];
    return PeriodTotals(
      prayersLogged: await _int(
        'SELECT COUNT(*) AS n FROM prayer_logs WHERE $live AND $inRange',
        range,
      ),
      prayersPrayed: await _int(
        'SELECT COUNT(*) AS n FROM prayer_logs '
        "WHERE $live AND $inRange AND status != 'missed'",
        range,
      ),
      prayersOnTime: await _int(
        'SELECT COUNT(*) AS n FROM prayer_logs '
        "WHERE $live AND $inRange AND status = 'onTime'",
        range,
      ),
      quranPages: await _int(
        'SELECT SUM(to_page - from_page + 1) AS n FROM quran_readings '
        'WHERE $live AND $inRange',
        range,
      ),
      studyMinutes: await _int(
        'SELECT SUM(minutes) AS n FROM study_sessions WHERE $live AND $inRange',
        range,
      ),
      workouts: await _int(
        'SELECT COUNT(*) AS n FROM workouts WHERE $live AND $inRange',
        range,
      ),
      habitCheckIns: await _int(
        'SELECT COUNT(*) AS n FROM habit_logs l JOIN habits h '
        "ON h.id = l.habit_id WHERE l.deleted_at IS NULL AND h.kind = 'good' "
        'AND l.day >= ? AND l.day <= ?',
        range,
      ),
      tasksDone: await _int(
        'SELECT COUNT(*) AS n FROM tasks WHERE $live '
        'AND completed_at >= ? AND completed_at <= ?',
        [
          Variable<Object>(fromUtc.millisecondsSinceEpoch ~/ 1000),
          Variable<Object>(toUtc.millisecondsSinceEpoch ~/ 1000),
        ],
      ),
      sleepHours: await _double(
        'SELECT AVG(((wake_minutes - bedtime_minutes + 1440) % 1440) / 60.0) '
        'AS n FROM day_logs WHERE $live AND $inRange '
        'AND wake_minutes IS NOT NULL AND bedtime_minutes IS NOT NULL',
        range,
      ),
      mood: await _double(
        'SELECT AVG(mood * 1.0) AS n FROM day_logs '
        'WHERE $live AND $inRange AND mood IS NOT NULL',
        range,
      ),
      waterGlasses: await _int(
        'SELECT SUM(water_glasses) AS n FROM day_logs WHERE $live AND $inRange',
        range,
      ),
    );
  }
}
