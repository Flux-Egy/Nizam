import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/revision.dart';

class RevisionRepository {
  RevisionRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Every topic, soonest review first (learnt topics last).
  Stream<List<RevisionTopic>> watchTopics() {
    final query = _db.select(_db.revisionTopics)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(
          expression: t.nextReview,
          nulls: NullsOrder.last,
        ),
      ]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          RevisionTopic(
            id: r.id,
            title: r.title,
            subjectId: r.subjectId,
            studiedOn: parseDayKey(r.studiedOn),
            stage: r.stage,
            nextReview: r.nextReview == null ? null : parseDayKey(r.nextReview!),
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> save(RevisionTopic topic) async {
    final row = RevisionTopicsCompanion(
      id: Value(topic.id),
      createdAt: Value(topic.createdAt.toUtc()),
      updatedAt: Value(_clock().toUtc()),
      isDirty: const Value(true),
      title: Value(topic.title),
      subjectId: Value(topic.subjectId),
      studiedOn: Value(dayKey(topic.studiedOn)),
      stage: Value(topic.stage),
      nextReview: Value(
        topic.nextReview == null ? null : dayKey(topic.nextReview!),
      ),
    );
    await _db
        .into(_db.revisionTopics)
        .insert(
          row,
          onConflict: DoUpdate(
            (_) => row.copyWith(createdAt: const Value.absent()),
          ),
        );
  }

  Future<void> delete(String id) {
    final now = _clock().toUtc();
    return (_db.update(_db.revisionTopics)..where((t) => t.id.equals(id)))
        .write(
          RevisionTopicsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
  }
}
