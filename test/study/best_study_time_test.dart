import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/study/domain/best_study_time.dart';
import 'package:nizam/features/study/domain/study.dart';

StudySession session(int day, int hour, int minute, int minutes) => StudySession(
  id: '$day-$hour-$minute',
  subjectId: 's',
  day: DateTime(2026, 1, day),
  startedAt: DateTime(2026, 1, day, hour, minute),
  minutes: minutes,
);

void main() {
  test('needs a few sessions before claiming a pattern', () {
    expect(BestStudyTime.from([session(1, 9, 0, 60)]), isNull);
    expect(BestStudyTime.from(const []), isNull);
  });

  test('finds the two-hour window with the most minutes', () {
    final best = BestStudyTime.from([
      session(1, 21, 0, 60),
      session(2, 22, 0, 60),
      session(3, 21, 30, 30),
      session(4, 8, 0, 20),
    ])!;
    expect(best.startHour, 21);
    expect(best.endHour, 23);
    expect(best.share, closeTo(150 / 170, 0.001));
  });

  test('a session that crosses the hour is split across both hours', () {
    final hours = BestStudyTime.minutesByHour([session(1, 9, 45, 30)]);
    expect(hours[9], 15);
    expect(hours[10], 15);
  });

  test('the window can wrap past midnight', () {
    final best = BestStudyTime.from([
      session(1, 23, 0, 60),
      session(2, 0, 0, 60),
      session(3, 23, 30, 30),
    ])!;
    expect(best.startHour, 23);
    expect(best.endHour, 1);
  });
}
