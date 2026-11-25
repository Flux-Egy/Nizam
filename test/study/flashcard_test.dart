import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/study/data/flashcard_repository.dart';
import 'package:nizam/features/study/domain/flashcard.dart';

import '../support/test_database.dart';

void main() {
  final day = DateTime(2026, 1, 14);
  final card = Flashcard(
    id: 'c1',
    question: 'q',
    answer: 'a',
    createdAt: day,
    nextReview: Flashcard.firstReview(day),
  );

  group('reviewedOn', () {
    test('knowing advances the stage and pushes the next review', () {
      final next = card.reviewedOn(addDays(day, 1), known: true);
      expect(next.stage, 1);
      expect(next.nextReview, addDays(day, 1 + 3));
      expect(next.isLearnt, isFalse);
    });

    test('knowing a final-stage card marks it learnt', () {
      var c = card;
      var d = day;
      while (!c.isLearnt) {
        d = c.nextReview!;
        c = c.reviewedOn(d, known: true);
      }
      expect(c.stage, Flashcard.intervals.length);
      expect(c.nextReview, isNull);
    });

    test('forgetting restarts the card with a review tomorrow', () {
      final advanced = card.reviewedOn(addDays(day, 1), known: true);
      final forgot = advanced.reviewedOn(addDays(day, 4), known: false);
      expect(forgot.stage, 0);
      expect(forgot.nextReview, addDays(day, 5));
    });
  });

  group('repository', () {
    test('saves, watches and deletes cards', () async {
      final repo = FlashcardRepository(
        createTestDatabase(),
        clock: () => day,
      );
      await repo.saveCard(card);
      var cards = await repo.watchCards().first;
      expect(cards.single.question, 'q');
      expect(cards.single.stage, 0);

      await repo.saveCard(card.reviewedOn(addDays(day, 1), known: true));
      cards = await repo.watchCards().first;
      expect(cards.single.stage, 1);

      await repo.deleteCard('c1');
      expect(await repo.watchCards().first, isEmpty);
    });
  });

  test('isDueOn compares whole days', () {
    expect(card.isDueOn(day), isFalse);
    expect(card.isDueOn(addDays(day, 1)), isTrue);
    expect(card.isDueOn(addDays(day, 10)), isTrue);
  });
}
