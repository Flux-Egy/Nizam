import '../../../core/time/day.dart';
import '../../growth/domain/revision.dart';

/// A question/answer card reviewed at growing intervals (spaced
/// repetition), like [RevisionTopic] but with an answer to recall.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    required this.createdAt,
    this.subjectId,
    this.stage = 0,
    this.nextReview,
  });

  /// Days after the previous review: 1, 3, 7, 21 and 60 (same scheme as
  /// the revision topics).
  static const List<int> intervals = RevisionTopic.intervals;

  final String id;
  final String? subjectId;
  final String question;
  final String answer;

  /// Reviews already remembered.
  final int stage;

  /// Null once every review is done.
  final DateTime? nextReview;
  final DateTime createdAt;

  bool get isLearnt => nextReview == null;

  bool isDueOn(DateTime day) =>
      nextReview != null && !nextReview!.isAfter(dateOnly(day));

  /// A new card: first review the next day.
  static DateTime firstReview(DateTime day) =>
      addDays(dateOnly(day), intervals.first);

  /// The card after a review done on [day]. Remembering advances the
  /// stage; forgetting starts the card over with a review tomorrow.
  /// Reviewing late does not punish: intervals count from the actual day.
  Flashcard reviewedOn(DateTime day, {required bool known}) {
    if (!known) {
      return Flashcard(
        id: id,
        subjectId: subjectId,
        question: question,
        answer: answer,
        createdAt: createdAt,
        stage: 0,
        nextReview: addDays(dateOnly(day), 1),
      );
    }
    final nextStage = stage + 1;
    return Flashcard(
      id: id,
      subjectId: subjectId,
      question: question,
      answer: answer,
      createdAt: createdAt,
      stage: nextStage,
      nextReview: nextStage >= intervals.length
          ? null
          : addDays(dateOnly(day), intervals[nextStage]),
    );
  }

  Flashcard copyWith({String? question, String? answer, String? subjectId}) =>
      Flashcard(
        id: id,
        subjectId: subjectId ?? this.subjectId,
        question: question ?? this.question,
        answer: answer ?? this.answer,
        createdAt: createdAt,
        stage: stage,
        nextReview: nextReview,
      );
}
