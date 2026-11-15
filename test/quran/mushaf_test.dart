import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/quran/data/mushaf.dart';
import 'package:nizam/features/quran/data/mushaf_meta.dart';
import 'package:nizam/features/quran/domain/quran_index.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Mushaf mushaf;
  setUpAll(() async => mushaf = await Mushaf.load(rootBundle));

  test('the full text and translation are bundled', () {
    expect(mushaf.isComplete, isTrue);
    expect(mushaf.arabic((surah: 1, ayah: 2)), startsWith('ٱلْحَمْدُ'));
    expect(
      mushaf.english((surah: 114, ayah: 6)),
      'From among the jinn and mankind."',
    );
  });

  test('the files keep the Tanzil copyright notice', () async {
    final text = await rootBundle.loadString(Mushaf.arabicAsset);
    expect(text, contains('Tanzil Quran Text'));
    expect(text, contains('CHANGING IT IS NOT ALLOWED'));
  });

  test('every ayah is on exactly one of the 604 pages', () {
    var total = 0;
    for (var p = 1; p <= Mushaf.pageCount; p++) {
      final ayahs = Mushaf.ayahsOnPage(p);
      expect(ayahs, isNotEmpty, reason: 'page $p');
      total += ayahs.length;
    }
    expect(total, Mushaf.ayahCount);
    expect(Mushaf.ayahsOnPage(1), hasLength(7));
    expect(Mushaf.ayahsOnPage(604).map((r) => r.surah).toSet(), {112, 113, 114});
  });

  test('pages agree with the mushaf index used by the wird', () {
    for (var s = 1; s <= 114; s++) {
      expect(Mushaf.surahStartPage(s), surahs[s - 1].startPage, reason: '$s');
    }
    for (var j = 1; j <= 30; j++) {
      expect(Mushaf.juzStartPage(j), juzStartPages[j - 1]);
    }
    expect(surahInfo, hasLength(114));
  });

  test('the basmala is shown as a heading, not repeated in ayah 1', () {
    final baqarah = mushaf.arabicForDisplay((surah: 2, ayah: 1));
    expect(baqarah.startsWith(mushaf.basmala), isFalse);
    expect(baqarah, isNotEmpty);
    // Al-Fatihah's first ayah is the basmala itself.
    expect(mushaf.arabicForDisplay((surah: 1, ayah: 1)), mushaf.basmala);
  });

  test('Arabic-Indic digits', () {
    expect(arabicDigits(255), '٢٥٥');
  });
}
