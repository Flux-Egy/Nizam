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
        DateTime.utc(weekStart.year, weekStart.month, weekStart.day)
            .millisecondsSinceEpoch ~/
        (7 * 24 * 60 * 60 * 1000);
    return values[(weekNumber + skips) % values.length];
  }
}
