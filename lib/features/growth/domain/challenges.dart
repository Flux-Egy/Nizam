/// Weekly challenges. One is suggested each week (Saturday to Friday); the
/// user accepts it or asks for another.
enum ChallengeKind {
  /// All five prayers on time, on 5 days.
  fiveOnTimeDays(5),

  /// Fajr on time every day of the week.
  fajrEveryDay(7),

  /// Read 50 pages of Quran.
  quranPages(50),

  /// Study 10 hours (600 minutes).
  studyMinutes(600),

  /// Train 3 times.
  workouts(3),

  /// Morning and evening adhkar on 5 days.
  adhkarDays(5),

  /// Reach the water target on 5 days.
  waterDays(5),

  /// Sleep 7 hours or more on 5 nights.
  sleepNights(5),

  /// Pray 10 prayers in congregation.
  congregation(10);

  const ChallengeKind(this.target);

  final int target;

  /// The challenge suggested for the week starting on [weekStart], before
  /// any re-roll. Rotates so consecutive weeks differ.
  static ChallengeKind suggestedFor(DateTime weekStart, {int skips = 0}) {
    final weekNumber =
        DateTime.utc(
          weekStart.year,
          weekStart.month,
          weekStart.day,
        ).millisecondsSinceEpoch ~/
        (7 * 24 * 60 * 60 * 1000);
    return values[(weekNumber + skips) % values.length];
  }
}

/// A friend's weekly challenge, decoded from their share code.
class SharedChallenge {
  const SharedChallenge({
    required this.kind,
    required this.progress,
    required this.weekStart,
  });

  final ChallengeKind kind;
  final int progress;
  final DateTime weekStart;
}

int _weekNumber(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
    (7 * 24 * 60 * 60 * 1000);

/// Offline "challenge a friend" codes: the challenge, its progress and the
/// week, packed into 7 easy-to-type digits (`NZM-1234567`). The last digit
/// is a checksum, so a typo is caught instead of showing a nonsense
/// comparison. Nothing leaves the phone except the code itself.
String encodeChallengeCode(
  ChallengeKind kind,
  int progress,
  DateTime weekStart,
) {
  final digits =
      '${kind.index}'
      '${progress.clamp(0, 999).toString().padLeft(3, '0')}'
      '${(_weekNumber(weekStart) % 100).toString().padLeft(2, '0')}';
  final check = digits.codeUnits.fold<int>(0, (sum, c) => sum + c - 48) % 10;
  return 'NZM-$digits$check';
}

/// Parses a code from [encodeChallengeCode], or returns null when it is
/// mistyped or not a challenge code.
SharedChallenge? decodeChallengeCode(String code) {
  final match = RegExp(r'^NZM-?(\d{7})$').firstMatch(code.trim().toUpperCase());
  if (match == null) return null;
  final digits = match.group(1)!;
  final body = digits.substring(0, 6);
  final check = int.parse(digits[6]);
  if (body.codeUnits.fold<int>(0, (sum, c) => sum + c - 48) % 10 != check) {
    return null;
  }
  final kindIndex = int.parse(body[0]);
  if (kindIndex >= ChallengeKind.values.length) return null;
  final progress = int.parse(body.substring(1, 4));
  final weekMod = int.parse(body.substring(4, 6));
  // Rebuild the full week number: the closest one to now with this ending.
  final now = _weekNumber(DateTime.now());
  var week = (now ~/ 100) * 100 + weekMod;
  if (week > now) week -= 100;
  final weekStart = DateTime.fromMillisecondsSinceEpoch(
    week * 7 * 24 * 60 * 60 * 1000,
    isUtc: true,
  );
  return SharedChallenge(
    kind: ChallengeKind.values[kindIndex],
    progress: progress,
    weekStart: weekStart,
  );
}
