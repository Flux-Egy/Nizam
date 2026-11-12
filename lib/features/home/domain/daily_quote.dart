/// What kind of text a [DailyQuote] is.
enum QuoteKind { ayah, hadith, wisdom }

/// A short piece of motivation shown on the Home screen.
class DailyQuote {
  const DailyQuote(this.kind, this.text, this.source);

  final QuoteKind kind;
  final String text;

  /// Surah and ayah number, hadith collection, or empty for app sayings.
  final String source;
}

/// Picks the quote for a given day.
///
/// The choice is deterministic: everyone sees the same quote all day, and it
/// changes at midnight. [offset] lets the user skip to another one.
DailyQuote quoteForDay(
  List<DailyQuote> quotes,
  DateTime day, {
  int offset = 0,
}) {
  final dayNumber = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(2024)).inDays;
  return quotes[(dayNumber + offset) % quotes.length];
}
