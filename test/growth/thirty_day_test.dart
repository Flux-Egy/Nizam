import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/growth/domain/thirty_day.dart';

void main() {
  final start = DateTime(2026, 1, 1);
  ThirtyDayChallenge fresh() => ThirtyDayChallenge(
    id: 'c',
    presetKey: 'fajr',
    title: 'T',
    startDay: dayKey(start),
  );

  test('day numbers run 1 to 30 and then the challenge is over', () {
    final c = fresh();
    expect(c.dayNumber(start), 1);
    expect(c.dayNumber(DateTime(2026, 1, 30)), 30);
    expect(c.isOver(DateTime(2026, 1, 30)), isFalse);
    expect(c.isOver(DateTime(2026, 1, 31)), isTrue);
    expect(c.dayNumber(DateTime(2025, 12, 31)), 0);
  });

  test('ticking counts, streaks, and unticking undoes it', () {
    var c = fresh();
    for (var d = 1; d <= 3; d++) {
      c = c.toggle(DateTime(2026, 1, d));
    }
    expect(c.completed, 3);
    expect(c.streak(DateTime(2026, 1, 3)), 3);
    expect(c.streak(DateTime(2026, 1, 4)), 3);
    expect(c.streak(DateTime(2026, 1, 6)), 0);
    c = c.toggle(DateTime(2026, 1, 3));
    expect(c.completed, 2);
  });

  test('days outside the 30 are ignored', () {
    final c = fresh().toggle(DateTime(2026, 3, 1)).toggle(DateTime(2025, 12, 1));
    expect(c.completed, 0);
  });

  test('badges at 7, 14, 21 and 30', () {
    var c = fresh();
    for (var d = 1; d <= 14; d++) {
      c = c.toggle(DateTime(2026, 1, d));
    }
    expect(c.badges, [7, 14]);
    expect(c.isComplete, isFalse);
    for (var d = 15; d <= 30; d++) {
      c = c.toggle(DateTime(2026, 1, d));
    }
    expect(c.badges, [7, 14, 21, 30]);
    expect(c.isComplete, isTrue);
  });

  test('saves and loads, ignoring bad data', () {
    final c = fresh().toggle(start);
    final back = ThirtyDayChallenge.decodeAll(
      ThirtyDayChallenge.encodeAll([c]),
    );
    expect(back.single.title, 'T');
    expect(back.single.doneDays, {'2026-01-01'});
    expect(ThirtyDayChallenge.decodeAll('not json'), isEmpty);
    expect(ThirtyDayChallenge.decodeAll('[1,{"id":"x"}]'), isEmpty);
    expect(ThirtyDayChallenge.decodeAll(null), isEmpty);
  });
}
