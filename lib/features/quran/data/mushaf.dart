import 'dart:isolate';

import 'package:flutter/services.dart';

import 'mushaf_meta.dart';

/// One ayah's position: surah 1–114, ayah from 1.
typedef AyahRef = ({int surah, int ayah});

/// The full Quran text (Tanzil Uthmani) and the Saheeh International
/// English translation, bundled with the app.
///
/// The files are shipped exactly as published, copyright notice included,
/// as the Tanzil licence requires; this class only reads them.
class Mushaf {
  Mushaf._(this._arabic, this._english);

  static const String arabicAsset = 'assets/quran/quran-uthmani.txt';
  static const String englishAsset = 'assets/quran/en.sahih.txt';
  static const int pageCount = 604;
  static const int ayahCount = 6236;

  final List<String> _arabic;
  final List<String> _english;

  /// Index of the first ayah of each surah in the flat ayah list.
  static final List<int> _offsets = () {
    final offsets = <int>[];
    var total = 0;
    for (final info in surahInfo) {
      offsets.add(total);
      total += info.$1;
    }
    return offsets;
  }();

  static Future<Mushaf> load(AssetBundle bundle) async {
    final arabicText = await bundle.loadString(arabicAsset, cache: false);
    final englishText = await bundle.loadString(englishAsset, cache: false);
    // Splitting 2.3 MB of text into 12,472 ayat takes long enough to drop
    // frames, so it happens on a background isolate.
    final (arabic, english) = await Isolate.run(
      () => (_parse(arabicText), _parse(englishText)),
    );
    return Mushaf._(arabic, english);
  }

  /// Builds a mushaf from file contents (used by tests).
  static Mushaf fromText(String arabic, String english) =>
      Mushaf._(_parse(arabic), _parse(english));

  /// `surah|ayah|text` lines, in order; comments and blank lines skipped.
  static List<String> _parse(String file) {
    final out = <String>[];
    for (final line in file.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final second = line.indexOf('|', line.indexOf('|') + 1);
      if (second < 0) continue;
      out.add(line.substring(second + 1).trimRight());
    }
    return out;
  }

  static int _index(AyahRef ref) => _offsets[ref.surah - 1] + ref.ayah - 1;

  bool get isComplete =>
      _arabic.length == ayahCount && _english.length == ayahCount;

  String arabic(AyahRef ref) => _arabic[_index(ref)];
  String english(AyahRef ref) => _english[_index(ref)];

  /// The basmala, as it opens Al-Fatihah.
  String get basmala => _arabic[0];

  /// The Arabic text for display. In this edition the first ayah of every
  /// surah except Al-Fatihah and At-Tawbah opens with the basmala; the
  /// reader shows the basmala as the surah's heading instead, so it is not
  /// repeated inside the ayah. The underlying text is not modified.
  String arabicForDisplay(AyahRef ref) {
    final text = arabic(ref);
    if (ref.ayah == 1 && ref.surah != 1 && ref.surah != 9) {
      final prefix = '$basmala ';
      if (text.startsWith(prefix)) return text.substring(prefix.length);
    }
    return text;
  }

  /// Every ayah on mushaf page [page] (1–604), in order.
  static List<AyahRef> ayahsOnPage(int page) {
    final start = pageStarts[page - 1];
    final end = pageStarts[page];
    final out = <AyahRef>[];
    var s = start.$1;
    var a = start.$2;
    while (s < end.$1 || (s == end.$1 && a < end.$2)) {
      out.add((surah: s, ayah: a));
      a++;
      if (a > surahInfo[s - 1].$1) {
        s++;
        a = 1;
      }
    }
    return out;
  }

  /// The page an ayah is on.
  static int pageOf(AyahRef ref) {
    var page = 1;
    for (var i = 0; i < pageCount; i++) {
      final (s, a) = pageStarts[i];
      if (s < ref.surah || (s == ref.surah && a <= ref.ayah)) page = i + 1;
    }
    return page;
  }

  /// The page a surah starts on.
  static int surahStartPage(int surah) => pageOf((surah: surah, ayah: 1));

  /// The page a juz (1–30) starts on.
  static int juzStartPage(int juz) {
    final (s, a) = juzStarts[juz - 1];
    return pageOf((surah: s, ayah: a));
  }
}

/// Arabic-Indic digits (٠١٢…), as printed in the mushaf.
String arabicDigits(int n) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((d) => digits[int.parse(d)]).join();
}
