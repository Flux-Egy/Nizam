import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/stats/domain/weekly_review.dart';

void main() {
  final today = DateTime(2026, 1, 14);
  String k(int offset) => dayKey(addDays(today, offset));

  test('summarises the last seven days against the seven before', () {
    final review = WeeklyReview.build(
      today: today,
      scores: {k(0): 80, k(-1): 60, k(-2): 0, k(-8): 50, k(-9): 70},
      moods: {k(0): 5, k(-1): 3},
    );
    expect(review.days.length, 7);
    expect(review.days.last, today);
    expect(review.averageScore, 70);
    expect(review.previousAverageScore, 60);
    expect(review.scoreChange, 10);
    expect(review.bestDayIndex, 6);
    expect(review.activeDays, 2);
    expect(review.averageMood, 4.0);
    expect(review.moods.last, 5);
  });

  test('an empty week has no averages and no best day', () {
    final review = WeeklyReview.build(today: today, scores: {}, moods: {});
    expect(review.averageScore, isNull);
    expect(review.scoreChange, isNull);
    expect(review.bestDayIndex, isNull);
    expect(review.averageMood, isNull);
    expect(review.activeDays, 0);
  });

  test('moodMonth has one cell per day with the logged mood', () {
    final feb = moodMonth(2026, 2, {'2026-02-03': 4});
    expect(feb.length, 28);
    expect(feb[2].mood, 4);
    expect(feb[0].mood, isNull);
    expect(moodMonth(2028, 2, {}).length, 29);
  });
}
