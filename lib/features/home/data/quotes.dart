import '../domain/daily_quote.dart';

/// Bundled motivation: ayat, hadith and short sayings. Stored in the app so
/// the Home screen always has something to show offline.
const List<DailyQuote> bundledQuotes = [
  DailyQuote(QuoteKind.ayah, 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا', 'الشرح: 5'),
  DailyQuote(
    QuoteKind.wisdom,
    'مش لازم تبقى أحسن واحد النهارده.. المهم تبقى أحسن من امبارح.',
    '',
  ),
  DailyQuote(
    QuoteKind.hadith,
    'أحبُّ الأعمالِ إلى اللهِ أدومُها وإن قلَّ',
    'متفق عليه',
  ),
  DailyQuote(
    QuoteKind.ayah,
    'وَأَن لَّيْسَ لِلْإِنسَانِ إِلَّا مَا سَعَىٰ',
    'النجم: 39',
  ),
  DailyQuote(
    QuoteKind.wisdom,
    'ابدأ بخمس دقايق بس. أصعب حاجة في أي مشوار هي أول خطوة.',
    '',
  ),
  DailyQuote(QuoteKind.ayah, 'وَقُل رَّبِّ زِدْنِي عِلْمًا', 'طه: 114'),
  DailyQuote(
    QuoteKind.hadith,
    'المؤمنُ القويُّ خيرٌ وأحبُّ إلى اللهِ من المؤمنِ الضعيفِ، وفي كلٍّ خيرٌ',
    'رواه مسلم',
  ),
  DailyQuote(
    QuoteKind.wisdom,
    'النظام بيغلب الحماس. الحماس بييجي ويروح، والعادة هي اللي بتكمّل.',
    '',
  ),
  DailyQuote(
    QuoteKind.ayah,
    'وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
    'الطلاق: 3',
  ),
  DailyQuote(
    QuoteKind.hadith,
    'احرِصْ على ما ينفعُك، واستعِنْ باللهِ ولا تعجِزْ',
    'رواه مسلم',
  ),
  DailyQuote(
    QuoteKind.wisdom,
    'ذاكر النهارده كأن الامتحان بكرة، وهتدخل الامتحان وانت مرتاح.',
    '',
  ),
  DailyQuote(
    QuoteKind.ayah,
    'إِنَّ اللَّهَ لَا يُغَيِّرُ مَا بِقَوْمٍ حَتَّىٰ يُغَيِّرُوا مَا بِأَنفُسِهِمْ',
    'الرعد: 11',
  ),
  DailyQuote(QuoteKind.wisdom, 'كل صلاة في وقتها بتظبط باقي يومك.', ''),
  DailyQuote(
    QuoteKind.ayah,
    'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
    'الرعد: 28',
  ),
  DailyQuote(
    QuoteKind.hadith,
    'نعمتانِ مغبونٌ فيهما كثيرٌ من الناسِ: الصحةُ والفراغُ',
    'رواه البخاري',
  ),
  DailyQuote(QuoteKind.wisdom, 'يوم وحش مش معناه حياة وحشة. قوم وكمّل.', ''),
  DailyQuote(
    QuoteKind.ayah,
    'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
    'البقرة: 286',
  ),
  DailyQuote(
    QuoteKind.wisdom,
    'نام بدري تصحى بدري.. واللي بيكسب الفجر بيكسب اليوم كله.',
    '',
  ),
  DailyQuote(
    QuoteKind.ayah,
    'وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰ',
    'الضحى: 5',
  ),
  DailyQuote(
    QuoteKind.hadith,
    'من سلك طريقًا يلتمسُ فيه علمًا سهَّل اللهُ له به طريقًا إلى الجنةِ',
    'رواه مسلم',
  ),
  DailyQuote(
    QuoteKind.wisdom,
    'ما تقارنش بدايتك بنهاية حد تاني. كل واحد وله سكّته.',
    '',
  ),
  DailyQuote(QuoteKind.ayah, 'فَاذْكُرُونِي أَذْكُرْكُمْ', 'البقرة: 152'),
  DailyQuote(QuoteKind.wisdom, 'الموبايل ممكن يستنى.. أحلامك لأ.', ''),
  DailyQuote(
    QuoteKind.ayah,
    'وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا',
    'العنكبوت: 69',
  ),
  DailyQuote(
    QuoteKind.hadith,
    'خيرُكم من تعلَّم القرآنَ وعلَّمه',
    'رواه البخاري',
  ),
  DailyQuote(QuoteKind.wisdom, 'جسمك أمانة: كُل كويس، اشرب مية، واتحرك.', ''),
  DailyQuote(QuoteKind.ayah, 'ادْعُونِي أَسْتَجِبْ لَكُمْ', 'غافر: 60'),
  DailyQuote(
    QuoteKind.wisdom,
    'ساعة مذاكرة بتركيز أحسن من أربع ساعات والموبايل جنبك.',
    '',
  ),
  DailyQuote(QuoteKind.ayah, 'وَمَا تَوْفِيقِي إِلَّا بِاللَّهِ', 'هود: 88'),
  DailyQuote(
    QuoteKind.wisdom,
    'اللي بتعمله كل يوم أهم من اللي بتعمله مرة كل فين وفين.',
    '',
  ),
  DailyQuote(
    QuoteKind.ayah,
    'إِنَّا لَا نُضِيعُ أَجْرَ مَنْ أَحْسَنَ عَمَلًا',
    'الكهف: 30',
  ),
  DailyQuote(
    QuoteKind.wisdom,
    'اكتب مهامك بالليل، وابدأ بأصعب واحدة الصبح.',
    '',
  ),
  DailyQuote(
    QuoteKind.ayah,
    'وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ',
    'البقرة: 45',
  ),
  DailyQuote(QuoteKind.wisdom, 'التعب بيروح والإنجاز بيفضل.', ''),
  DailyQuote(
    QuoteKind.ayah,
    'وَعَسَىٰ أَن تَكْرَهُوا شَيْئًا وَهُوَ خَيْرٌ لَّكُمْ',
    'البقرة: 216',
  ),
  DailyQuote(
    QuoteKind.wisdom,
    'خطوة صغيرة كل يوم بتوصّلك أبعد من قفزة كبيرة مرة واحدة.',
    '',
  ),
];
