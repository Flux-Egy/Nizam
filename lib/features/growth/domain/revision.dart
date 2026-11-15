import '../../../core/time/day.dart';

/// A topic studied once and then revised at growing intervals, so it moves
/// into long-term memory (spaced repetition).
class RevisionTopic {
  const RevisionTopic({
    required this.id,
    required this.title,
    required this.studiedOn,
    required this.createdAt,
    this.subjectId,
    this.stage = 0,
    this.nextReview,
  });

  /// Days after the previous review for each review: 1, 3, 7, 21 and 60.
  static const List<int> intervals = [1, 3, 7, 21, 60];

  final String id;
  final String title;
  final String? subjectId;
  final DateTime studiedOn;

  /// Reviews already done.
  final int stage;

  /// Null once every review is done.
  final DateTime? nextReview;
  final DateTime createdAt;

  bool get isLearnt => nextReview == null;

  bool isDueOn(DateTime day) =>
      nextReview != null && !nextReview!.isAfter(dateOnly(day));

  /// A new topic studied on [day]: first review the next day.
  static DateTime firstReview(DateTime day) =>
      addDays(dateOnly(day), intervals.first);

  /// The topic after a review done on [day]. Reviewing late does not
  /// punish: the next interval counts from the actual review day.
  RevisionTopic reviewedOn(DateTime day) {
    final nextStage = stage + 1;
    return RevisionTopic(
      id: id,
      title: title,
      subjectId: subjectId,
      studiedOn: studiedOn,
      createdAt: createdAt,
      stage: nextStage,
      nextReview: nextStage >= intervals.length
          ? null
          : addDays(dateOnly(day), intervals[nextStage]),
    );
  }
}
