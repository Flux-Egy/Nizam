import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/recovery.dart';

/// The recovery section's storage: the log of urges and slips, the user's own
/// plan (reasons and replacement actions) and the friction checklist.
class RecoveryRepository {
  RecoveryRepository(this._db, {DateTime Function()? clock, String Function()? newId})
    : _clock = clock ?? DateTime.now,
      _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final DateTime Function() _clock;
  final String Function() _newId;

  DateTime _now() => _clock().toUtc();

  // ── The log ───────────────────────────────────────────────────────────

  /// Every logged moment, newest first.
  Stream<List<RecoveryEvent>> watchEvents({int limit = 200}) {
    final query = _db.select(_db.recoveryEvents)
      ..where((e) => e.deletedAt.isNull())
      ..orderBy([(e) => OrderingTerm.desc(e.at)])
      ..limit(limit);
    return query.watch().map((rows) => [for (final r in rows) _event(r)]);
  }

  Future<List<RecoveryEvent>> allEvents() async {
    final query = _db.select(_db.recoveryEvents)
      ..where((e) => e.deletedAt.isNull());
    final rows = await query.get();
    return [for (final r in rows) _event(r)];
  }

  RecoveryEvent _event(RecoveryEventRow row) => RecoveryEvent(
    id: row.id,
    kind: row.kind,
    at: row.at.toLocal(),
    intensity: row.intensity,
    trigger: row.trigger,
    outcome: row.outcome,
    actionTaken: row.actionTaken,
    note: row.note,
  );

  /// Logs "I am having an urge right now" and returns its id, so the screen
  /// that follows can attach a trigger, an action and the outcome to it.
  Future<String> startUrge({
    RecoveryIntensity intensity = RecoveryIntensity.medium,
    RecoveryTrigger? trigger,
  }) async {
    final now = _clock();
    final id = _newId();
    final at = now.toUtc();
    await _db
        .into(_db.recoveryEvents)
        .insert(
          RecoveryEventsCompanion.insert(
            id: id,
            createdAt: at,
            updatedAt: at,
            kind: RecoveryEventKind.urge,
            at: at,
            day: dayKey(now),
            intensity: intensity,
            trigger: Value(trigger),
          ),
        );
    return id;
  }

  Future<void> setUrgeTrigger(String id, RecoveryTrigger? trigger) {
    return (_db.update(_db.recoveryEvents)..where((e) => e.id.equals(id)))
        .write(
          RecoveryEventsCompanion(
            trigger: Value(trigger),
            updatedAt: Value(_now()),
            isDirty: const Value(true),
          ),
        );
  }

  /// Closes an urge: [RecoveryOutcome.passed] when he got through it,
  /// [RecoveryOutcome.slipped] when he did not.
  Future<void> closeUrge(
    String id, {
    required RecoveryOutcome outcome,
    String actionTaken = '',
    String note = '',
  }) {
    return (_db.update(_db.recoveryEvents)..where((e) => e.id.equals(id)))
        .write(
          RecoveryEventsCompanion(
            outcome: Value(outcome),
            actionTaken: Value(actionTaken),
            note: Value(note),
            updatedAt: Value(_now()),
            isDirty: const Value(true),
          ),
        );
  }

  /// A slip logged on its own, without an urge before it.
  Future<String> logSlip({
    RecoveryTrigger? trigger,
    RecoveryIntensity intensity = RecoveryIntensity.strong,
    String note = '',
  }) async {
    final now = _clock();
    final id = _newId();
    final at = now.toUtc();
    await _db
        .into(_db.recoveryEvents)
        .insert(
          RecoveryEventsCompanion.insert(
            id: id,
            createdAt: at,
            updatedAt: at,
            kind: RecoveryEventKind.slip,
            at: at,
            day: dayKey(now),
            intensity: intensity,
            trigger: Value(trigger),
            note: Value(note),
          ),
        );
    return id;
  }

  Future<void> deleteEvent(String id) {
    final now = _now();
    return (_db.update(_db.recoveryEvents)..where((e) => e.id.equals(id)))
        .write(
          RecoveryEventsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
  }

  // ── The plan ──────────────────────────────────────────────────────────

  /// Adds the built-in replacement actions once. Safe to call on every start.
  Future<void> ensureBuiltinActions() async {
    final existing = await (_db.select(
      _db.recoveryPlanItems,
    )..where((p) => p.builtin.equals(true) & p.deletedAt.isNull())).get();
    if (existing.isNotEmpty) return;
    final now = _now();
    for (var i = 0; i < builtinActionKeys.length; i++) {
      await _db
          .into(_db.recoveryPlanItems)
          .insert(
            RecoveryPlanItemsCompanion.insert(
              id: 'builtin_${builtinActionKeys[i]}',
              createdAt: now,
              updatedAt: now,
              kind: RecoveryPlanKind.action,
              label: builtinActionKeys[i],
              builtin: const Value(true),
              sortOrder: Value(i),
              isDirty: const Value(false),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Stream<List<RecoveryPlanItem>> watchPlan() {
    final query = _db.select(_db.recoveryPlanItems)
      ..where((p) => p.deletedAt.isNull())
      ..orderBy([
        (p) => OrderingTerm.asc(p.sortOrder),
        (p) => OrderingTerm.asc(p.createdAt),
      ]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          RecoveryPlanItem(
            id: r.id,
            kind: r.kind,
            label: r.label,
            builtin: r.builtin,
            sortOrder: r.sortOrder,
            timesUsed: r.timesUsed,
            timesHelped: r.timesHelped,
          ),
      ],
    );
  }

  Future<void> addPlanItem(RecoveryPlanKind kind, String label) async {
    final text = label.trim();
    if (text.isEmpty) return;
    final now = _now();
    await _db
        .into(_db.recoveryPlanItems)
        .insert(
          RecoveryPlanItemsCompanion.insert(
            id: _newId(),
            createdAt: now,
            updatedAt: now,
            kind: kind,
            label: text,
            sortOrder: const Value(100),
          ),
        );
  }

  Future<void> deletePlanItem(String id) {
    final now = _now();
    return (_db.update(_db.recoveryPlanItems)..where((p) => p.id.equals(id)))
        .write(
          RecoveryPlanItemsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
  }

  /// Counts that an action was started, and whether it got him through.
  ///
  /// [countUse] is false when the action was already counted as started and
  /// this call only records that it worked.
  Future<void> markActionUsed(
    String id, {
    bool helped = false,
    bool countUse = true,
  }) async {
    final row = await (_db.select(
      _db.recoveryPlanItems,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (_db.update(_db.recoveryPlanItems)..where((p) => p.id.equals(id)))
        .write(
          RecoveryPlanItemsCompanion(
            timesUsed: Value(row.timesUsed + (countUse ? 1 : 0)),
            timesHelped: Value(row.timesHelped + (helped ? 1 : 0)),
            updatedAt: Value(_now()),
            isDirty: const Value(true),
          ),
        );
  }

  // ── The checklist ─────────────────────────────────────────────────────

  Stream<Set<String>> watchDoneSteps() {
    final query = _db.select(_db.recoverySteps)
      ..where((s) => s.deletedAt.isNull() & s.done.equals(true));
    return query.watch().map((rows) => {for (final r in rows) r.stepKey});
  }

  Future<void> setStepDone(String key, bool done) async {
    final now = _now();
    final id = 'step_$key';
    final existing = await (_db.select(
      _db.recoverySteps,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.recoverySteps)
          .insert(
            RecoveryStepsCompanion.insert(
              id: id,
              createdAt: now,
              updatedAt: now,
              stepKey: key,
              done: Value(done),
            ),
          );
      return;
    }
    await (_db.update(_db.recoverySteps)..where((s) => s.id.equals(id))).write(
      RecoveryStepsCompanion(
        done: Value(done),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }
}
