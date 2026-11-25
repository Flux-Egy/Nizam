import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/growth/domain/challenges.dart';

void main() {
  final weekStart = DateTime(2026, 1, 3);

  test('round-trips kind and progress', () {
    final code = encodeChallengeCode(ChallengeKind.workouts, 3, weekStart);
    expect(code, startsWith('NZM-'));
    final decoded = decodeChallengeCode(code);
    expect(decoded, isNotNull);
    expect(decoded!.kind, ChallengeKind.workouts);
    expect(decoded.progress, 3);
  });

  test('accepts the code without the dash and in lower case', () {
    final code = encodeChallengeCode(ChallengeKind.studyMinutes, 42, weekStart)
        .replaceAll('-', '')
        .toLowerCase();
    expect(decodeChallengeCode(code)?.progress, 42);
  });

  test('rejects typos via the checksum', () {
    final code = encodeChallengeCode(ChallengeKind.fajrEveryDay, 5, weekStart);
    final last = (int.parse(code[code.length - 1]) + 1) % 10;
    final typo = '${code.substring(0, code.length - 1)}$last';
    expect(decodeChallengeCode(typo), isNull);
  });

  test('rejects unknown kinds and non-codes', () {
    expect(decodeChallengeCode('NZM-9000000'), isNull);
    expect(decodeChallengeCode('hello'), isNull);
    expect(decodeChallengeCode(''), isNull);
  });

  test('clamps progress beyond 999', () {
    final code = encodeChallengeCode(ChallengeKind.studyMinutes, 1500, weekStart);
    expect(decodeChallengeCode(code)?.progress, 999);
  });
}
