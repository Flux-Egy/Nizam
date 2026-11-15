/// The collections of adhkar the app offers.
enum AdhkarCategory {
  /// After Fajr until the sun is high.
  morning,

  /// After Asr until Maghrib (or later in the evening).
  evening,

  /// Right after each obligatory prayer.
  afterPrayer,

  /// Before going to sleep.
  sleep,
}

/// One remembrance: its text, how many times to say it, and where it is
/// narrated.
class Dhikr {
  const Dhikr({
    required this.text,
    required this.source,
    this.count = 1,
    this.virtueAr,
    this.virtueEn,
  });

  /// Arabic text, shown as is in both languages.
  final String text;

  /// Where it is narrated, e.g. "مسلم" or "البقرة: 255".
  final String source;

  /// How many times to repeat it.
  final int count;

  /// A short note on its reward, if any.
  final String? virtueAr;
  final String? virtueEn;

  String? virtue(String languageCode) =>
      languageCode == 'ar' ? virtueAr : (virtueEn ?? virtueAr);
}
