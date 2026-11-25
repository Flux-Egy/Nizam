import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/flashcard.dart';

/// Flashcards in the local database.
class FlashcardRepository {
  FlashcardRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  Flashcard _toDomain(FlashcardRow r) => Flashcard(
    id: r.id,
    subjectId: r.subjectId,
    question: r.question,
    answer: r.answer,
    stage: r.stage,
    nextReview: r.nextReview == null ? null : parseDayKey(r.nextReview!),
    createdAt: r.createdAt.toLocal(),
  );

  /// Every card, due ones first then newest.
  Stream<List<Flashcard>> watchCards() {
    final query = _db.select(_db.flashcards)
      ..where((f) => f.deletedAt.isNull())
      ..orderBy([(f) => OrderingTerm.desc(f.createdAt)]);
    return query.watch().map((rows) => [for (final r in rows) _toDomain(r)]);
  }

  Future<void> saveCard(Flashcard card) async {
    final now = _now();
    await _db
        .into(_db.flashcards)
        .insert(
          FlashcardsCompanion(
            id: Value(card.id),
            createdAt: Value(card.createdAt.toUtc()),
            updatedAt: Value(now),
            isDirty: const Value(true),
            subjectId: Value(card.subjectId),
            question: Value(card.question),
            answer: Value(card.answer),
            stage: Value(card.stage),
            nextReview: Value(
              card.nextReview == null ? null : dayKey(card.nextReview!),
            ),
          ),
          onConflict: DoUpdate(
            (_) => FlashcardsCompanion(
              updatedAt: Value(now),
              isDirty: const Value(true),
              subjectId: Value(card.subjectId),
              question: Value(card.question),
              answer: Value(card.answer),
              stage: Value(card.stage),
              nextReview: Value(
                card.nextReview == null ? null : dayKey(card.nextReview!),
              ),
            ),
          ),
        );
  }

  Future<void> deleteCard(String id) {
    final now = _now();
    return (_db.update(_db.flashcards)..where((f) => f.id.equals(id))).write(
      FlashcardsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }
}
