/// Where things are in the standard Madani mushaf (604 pages): the page
/// each surah and each juz starts on. Used to describe a reading position
/// ("Al-Kahf, juz 15, page 293") without bundling the Quran text.
library;

const int quranPages = 604;

class Surah {
  const Surah(this.number, this.nameAr, this.nameEn, this.startPage);

  final int number;
  final String nameAr;
  final String nameEn;
  final int startPage;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

/// The 114 surahs with the page each starts on.
final List<Surah> surahs = [
  for (final (index, (ar, en, page)) in _surahData.indexed)
    Surah(index + 1, ar, en, page),
];

const List<(String, String, int)> _surahData = [
  ('الفاتحة', "Al-Fatihah", 1),
  ('البقرة', "Al-Baqarah", 2),
  ('آل عمران', "Al-Imran", 50),
  ('النساء', "An-Nisa", 77),
  ('المائدة', "Al-Ma'idah", 106),
  ('الأنعام', "Al-An'am", 128),
  ('الأعراف', "Al-A'raf", 151),
  ('الأنفال', "Al-Anfal", 177),
  ('التوبة', "At-Tawbah", 187),
  ('يونس', "Yunus", 208),
  ('هود', "Hud", 221),
  ('يوسف', "Yusuf", 235),
  ('الرعد', "Ar-Ra'd", 249),
  ('إبراهيم', "Ibrahim", 255),
  ('الحجر', "Al-Hijr", 262),
  ('النحل', "An-Nahl", 267),
  ('الإسراء', "Al-Isra", 282),
  ('الكهف', "Al-Kahf", 293),
  ('مريم', "Maryam", 305),
  ('طه', "Ta-Ha", 312),
  ('الأنبياء', "Al-Anbiya", 322),
  ('الحج', "Al-Hajj", 332),
  ('المؤمنون', "Al-Mu'minun", 342),
  ('النور', "An-Nur", 350),
  ('الفرقان', "Al-Furqan", 359),
  ('الشعراء', "Ash-Shu'ara", 367),
  ('النمل', "An-Naml", 377),
  ('القصص', "Al-Qasas", 385),
  ('العنكبوت', "Al-Ankabut", 396),
  ('الروم', "Ar-Rum", 404),
  ('لقمان', "Luqman", 411),
  ('السجدة', "As-Sajdah", 415),
  ('الأحزاب', "Al-Ahzab", 418),
  ('سبأ', "Saba", 428),
  ('فاطر', "Fatir", 434),
  ('يس', "Ya-Sin", 440),
  ('الصافات', "As-Saffat", 446),
  ('ص', "Sad", 453),
  ('الزمر', "Az-Zumar", 458),
  ('غافر', "Ghafir", 467),
  ('فصلت', "Fussilat", 477),
  ('الشورى', "Ash-Shura", 483),
  ('الزخرف', "Az-Zukhruf", 489),
  ('الدخان', "Ad-Dukhan", 496),
  ('الجاثية', "Al-Jathiyah", 499),
  ('الأحقاف', "Al-Ahqaf", 502),
  ('محمد', "Muhammad", 507),
  ('الفتح', "Al-Fath", 511),
  ('الحجرات', "Al-Hujurat", 515),
  ('ق', "Qaf", 518),
  ('الذاريات', "Adh-Dhariyat", 520),
  ('الطور', "At-Tur", 523),
  ('النجم', "An-Najm", 526),
  ('القمر', "Al-Qamar", 528),
  ('الرحمن', "Ar-Rahman", 531),
  ('الواقعة', "Al-Waqi'ah", 534),
  ('الحديد', "Al-Hadid", 537),
  ('المجادلة', "Al-Mujadilah", 542),
  ('الحشر', "Al-Hashr", 545),
  ('الممتحنة', "Al-Mumtahanah", 549),
  ('الصف', "As-Saff", 551),
  ('الجمعة', "Al-Jumu'ah", 553),
  ('المنافقون', "Al-Munafiqun", 554),
  ('التغابن', "At-Taghabun", 556),
  ('الطلاق', "At-Talaq", 558),
  ('التحريم', "At-Tahrim", 560),
  ('الملك', "Al-Mulk", 562),
  ('القلم', "Al-Qalam", 564),
  ('الحاقة', "Al-Haqqah", 566),
  ('المعارج', "Al-Ma'arij", 568),
  ('نوح', "Nuh", 570),
  ('الجن', "Al-Jinn", 572),
  ('المزمل', "Al-Muzzammil", 574),
  ('المدثر', "Al-Muddaththir", 575),
  ('القيامة', "Al-Qiyamah", 577),
  ('الإنسان', "Al-Insan", 578),
  ('المرسلات', "Al-Mursalat", 580),
  ('النبأ', "An-Naba", 582),
  ('النازعات', "An-Nazi'at", 583),
  ('عبس', "Abasa", 585),
  ('التكوير', "At-Takwir", 586),
  ('الانفطار', "Al-Infitar", 587),
  ('المطففين', "Al-Mutaffifin", 587),
  ('الانشقاق', "Al-Inshiqaq", 589),
  ('البروج', "Al-Buruj", 590),
  ('الطارق', "At-Tariq", 591),
  ('الأعلى', "Al-A'la", 591),
  ('الغاشية', "Al-Ghashiyah", 592),
  ('الفجر', "Al-Fajr", 593),
  ('البلد', "Al-Balad", 594),
  ('الشمس', "Ash-Shams", 595),
  ('الليل', "Al-Layl", 595),
  ('الضحى', "Ad-Duha", 596),
  ('الشرح', "Ash-Sharh", 596),
  ('التين', "At-Tin", 597),
  ('العلق', "Al-Alaq", 597),
  ('القدر', "Al-Qadr", 598),
  ('البينة', "Al-Bayyinah", 598),
  ('الزلزلة', "Az-Zalzalah", 599),
  ('العاديات', "Al-Adiyat", 599),
  ('القارعة', "Al-Qari'ah", 600),
  ('التكاثر', "At-Takathur", 600),
  ('العصر', "Al-Asr", 601),
  ('الهمزة', "Al-Humazah", 601),
  ('الفيل', "Al-Fil", 601),
  ('قريش', "Quraysh", 602),
  ('الماعون', "Al-Ma'un", 602),
  ('الكوثر', "Al-Kawthar", 602),
  ('الكافرون', "Al-Kafirun", 603),
  ('النصر', "An-Nasr", 603),
  ('المسد', "Al-Masad", 603),
  ('الإخلاص', "Al-Ikhlas", 604),
  ('الفلق', "Al-Falaq", 604),
  ('الناس', "An-Nas", 604),
];

/// The page each of the 30 ajza' starts on.
const List<int> juzStartPages = [
  1, 22, 42, 62, 82, 102, 121, 142, 162, 182, //
  201, 222, 242, 262, 282, 302, 322, 342, 362, 382, //
  402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
];

/// [page] kept within 1–604.
int clampPage(int page) => page.clamp(1, quranPages);

/// The juz (1–30) that [page] belongs to.
int juzOfPage(int page) {
  final p = clampPage(page);
  var juz = 1;
  for (var i = 0; i < juzStartPages.length; i++) {
    if (juzStartPages[i] <= p) juz = i + 1;
  }
  return juz;
}

/// The surah that [page] starts in (the last one beginning on or before
/// it).
Surah surahOfPage(int page) {
  final p = clampPage(page);
  var result = surahs.first;
  for (final surah in surahs) {
    if (surah.startPage > p) break;
    // Several short surahs share a page; report the first one on it.
    if (surah.startPage > result.startPage) result = surah;
  }
  return result;
}
