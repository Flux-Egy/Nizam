import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/home/data/quotes.dart';
import 'package:nizam/features/home/domain/daily_quote.dart';
import 'package:nizam/features/home/domain/life_score.dart';

void main() {
  group('LifeScore', () {
    test('is empty when nothing is planned', () {
      final score = LifeScore.from(
        habitsDone: 0,
        habitsTotal: 0,
        tasksDone: 0,
        tasksTotal: 0,
      );
      expect(score.isEmpty, isTrue);
      expect(score.percent, 0);
    });

    test('is 100 when everything is done', () {
      final score = LifeScore.from(
        habitsDone: 4,
        habitsTotal: 4,
        tasksDone: 2,
        tasksTotal: 2,
      );
      expect(score.percent, 100);
    });

    test('weighs habits more than tasks', () {
      // Habits 50% (weight 3) + tasks 100% (weight 2) = 70%.
      final score = LifeScore.from(
        habitsDone: 1,
        habitsTotal: 2,
        tasksDone: 3,
        tasksTotal: 3,
      );
      expect(score.percent, 70);
    });

    test('ignores areas with nothing planned', () {
      final score = LifeScore.from(
        habitsDone: 1,
        habitsTotal: 4,
        tasksDone: 0,
        tasksTotal: 0,
      );
      expect(score.percent, 25);
      expect(score.active.single.area, ScoreArea.habits);
    });
  });

  group('quoteForDay', () {
    test('is stable within a day and changes the next day', () {
      final day = DateTime(2026, 1, 14);
      final morning = quoteForDay(bundledQuotes, day);
      final evening = quoteForDay(bundledQuotes, DateTime(2026, 1, 14, 22));
      final tomorrow = quoteForDay(bundledQuotes, DateTime(2026, 1, 15));
      expect(evening.text, morning.text);
      expect(tomorrow.text, isNot(morning.text));
    });

    test('offset cycles through every quote', () {
      final day = DateTime(2026, 1, 14);
      final seen = {
        for (var i = 0; i < bundledQuotes.length; i++)
          quoteForDay(bundledQuotes, day, offset: i).text,
      };
      expect(seen, hasLength(bundledQuotes.length));
    });
  });

  test('bundled quotes are well formed', () {
    expect(bundledQuotes, isNotEmpty);
    for (final quote in bundledQuotes) {
      expect(quote.text.trim(), isNotEmpty);
      // Ayat and hadith must always say where they come from.
      if (quote.kind != QuoteKind.wisdom) {
        expect(quote.source, isNotEmpty, reason: quote.text);
      }
    }
  });
}
