import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/habits/domain/habit_suggestions.dart';

void main() {
  test('owned habits are dropped and complements come first', () {
    final list = complementarySuggestions(['dumbbell']);
    expect(list.any((s) => s.iconKey == 'dumbbell'), isFalse);
    expect(['water', 'bedtime', 'walk'], contains(list.first.iconKey));
  });

  test('no habits keeps the original list', () {
    expect(
      complementarySuggestions(const []).map((s) => s.iconKey),
      habitSuggestions.map((s) => s.iconKey),
    );
  });
}
