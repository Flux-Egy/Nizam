import '../domain/dhikr.dart';

/// The bundled adhkar, from Hisn al-Muslim. Texts are written without
/// diacritics; sources name the collection the narration is found in.

const String _taawwudh = 'أعوذ بالله من الشيطان الرجيم';
const String _basmala = 'بسم الله الرحمن الرحيم';

const Dhikr _ayatAlKursi = Dhikr(
  text: _ayatAlKursiText,
  source: 'البقرة: 255',
  virtueAr: 'من قالها حين يصبح أُجير من الجن حتى يمسي، ومن قالها حين يمسي '
      'أُجير منهم حتى يصبح.',
  virtueEn: 'Protection until evening when said in the morning, and until '
      'morning when said in the evening.',
);

Dhikr _ikhlas(int count) => Dhikr(
  text:
      '$_basmala\n'
      'قل هو الله أحد ۝ الله الصمد ۝ لم يلد ولم يولد ۝ ولم يكن له كفوا أحد',
  source: 'الإخلاص',
  count: count,
);

Dhikr _falaq(int count) => Dhikr(
  text:
      '$_basmala\n'
      'قل أعوذ برب الفلق ۝ من شر ما خلق ۝ ومن شر غاسق إذا وقب ۝ ومن شر '
      'النفاثات في العقد ۝ ومن شر حاسد إذا حسد',
  source: 'الفلق',
  count: count,
);

Dhikr _nas(int count) => Dhikr(
  text:
      '$_basmala\n'
      'قل أعوذ برب الناس ۝ ملك الناس ۝ إله الناس ۝ من شر الوسواس الخناس ۝ '
      'الذي يوسوس في صدور الناس ۝ من الجنة والناس',
  source: 'الناس',
  count: count,
);

const Dhikr _sayyidAlIstighfar = Dhikr(
  text:
      'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك '
      'ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي، '
      'فاغفر لي فإنه لا يغفر الذنوب إلا أنت',
  source: 'البخاري',
  virtueAr: 'سيد الاستغفار.',
  virtueEn: 'The master of seeking forgiveness.',
);

const List<Dhikr> _morningAndEvening = [
  Dhikr(
    text:
        'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع '
        'العليم',
    source: 'أبو داود والترمذي',
    count: 3,
    virtueAr: 'لم يضره شيء.',
    virtueEn: 'Nothing will harm the one who says it.',
  ),
  Dhikr(
    text:
        'رضيت بالله ربا، وبالإسلام دينا، وبمحمد صلى الله عليه وسلم نبيا',
    source: 'أبو داود',
    count: 3,
  ),
  Dhikr(
    text:
        'يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي '
        'طرفة عين',
    source: 'الحاكم',
  ),
  Dhikr(
    text:
        'اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا '
        'إله إلا أنت',
    source: 'أبو داود',
    count: 3,
  ),
  Dhikr(
    text: 'حسبي الله لا إله إلا هو، عليه توكلت، وهو رب العرش العظيم',
    source: 'أبو داود',
    count: 7,
  ),
  Dhikr(
    text: 'سبحان الله وبحمده',
    source: 'مسلم',
    count: 100,
    virtueAr: 'حُطّت خطاياه وإن كانت مثل زبد البحر.',
    virtueEn: 'Sins are wiped away, even if like the foam of the sea.',
  ),
];

const Dhikr _tahlil100 = Dhikr(
  text:
      'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء '
      'قدير',
  source: 'البخاري ومسلم',
  count: 100,
  virtueAr: 'كانت له عدل عشر رقاب، وكُتبت له مائة حسنة، ومُحيت عنه مائة '
      'سيئة، وكانت له حرزا من الشيطان.',
  virtueEn: 'Like freeing ten slaves, a hundred good deeds written, a '
      'hundred bad deeds erased, and protection from Shaytan.',
);

/// Every collection, in the order it is shown.
final Map<AdhkarCategory, List<Dhikr>> bundledAdhkar = {
  AdhkarCategory.morning: [
    _ayatAlKursi,
    _ikhlas(3),
    _falaq(3),
    _nas(3),
    const Dhikr(
      text:
          'أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك '
          'له، له الملك وله الحمد وهو على كل شيء قدير، رب أسألك خير ما في '
          'هذا اليوم وخير ما بعده، وأعوذ بك من شر ما في هذا اليوم وشر ما '
          'بعده، رب أعوذ بك من الكسل وسوء الكبر، رب أعوذ بك من عذاب في النار '
          'وعذاب في القبر',
      source: 'مسلم',
    ),
    const Dhikr(
      text:
          'اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور',
      source: 'الترمذي',
    ),
    _sayyidAlIstighfar,
    const Dhikr(
      text:
          'سبحان الله وبحمده، عدد خلقه، ورضا نفسه، وزنة عرشه، ومداد كلماته',
      source: 'مسلم',
      count: 3,
    ),
    ..._morningAndEvening,
    _tahlil100,
  ],
  AdhkarCategory.evening: [
    _ayatAlKursi,
    _ikhlas(3),
    _falaq(3),
    _nas(3),
    const Dhikr(
      text:
          'أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك '
          'له، له الملك وله الحمد وهو على كل شيء قدير، رب أسألك خير ما في '
          'هذه الليلة وخير ما بعدها، وأعوذ بك من شر ما في هذه الليلة وشر ما '
          'بعدها، رب أعوذ بك من الكسل وسوء الكبر، رب أعوذ بك من عذاب في النار '
          'وعذاب في القبر',
      source: 'مسلم',
    ),
    const Dhikr(
      text:
          'اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير',
      source: 'الترمذي',
    ),
    _sayyidAlIstighfar,
    const Dhikr(
      text: 'أعوذ بكلمات الله التامات من شر ما خلق',
      source: 'مسلم',
      count: 3,
    ),
    ..._morningAndEvening,
  ],
  AdhkarCategory.afterPrayer: [
    const Dhikr(text: 'أستغفر الله', source: 'مسلم', count: 3),
    const Dhikr(
      text: 'اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام',
      source: 'مسلم',
    ),
    const Dhikr(
      text:
          'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء '
          'قدير، اللهم لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد '
          'منك الجد',
      source: 'البخاري ومسلم',
    ),
    const Dhikr(text: 'سبحان الله', source: 'مسلم', count: 33),
    const Dhikr(text: 'الحمد لله', source: 'مسلم', count: 33),
    const Dhikr(text: 'الله أكبر', source: 'مسلم', count: 33),
    const Dhikr(
      text:
          'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء '
          'قدير',
      source: 'مسلم',
      virtueAr: 'غُفرت خطاياه وإن كانت مثل زبد البحر.',
      virtueEn: 'Sins forgiven, even if like the foam of the sea.',
    ),
    const Dhikr(
      text: _ayatAlKursiText,
      source: 'البقرة: 255 · النسائي',
      virtueAr: 'لم يمنعه من دخول الجنة إلا أن يموت.',
      virtueEn: 'Nothing stands between its reciter and Paradise but death.',
    ),
    _ikhlas(1),
    _falaq(1),
    _nas(1),
  ],
  AdhkarCategory.sleep: [
    const Dhikr(
      text:
          'باسمك ربي وضعت جنبي، وبك أرفعه، فإن أمسكت نفسي فارحمها، وإن '
          'أرسلتها فاحفظها بما تحفظ به عبادك الصالحين',
      source: 'البخاري ومسلم',
    ),
    const Dhikr(
      text: _ayatAlKursiText,
      source: 'البقرة: 255 · البخاري',
      virtueAr: 'لا يزال عليك من الله حافظ، ولا يقربك شيطان حتى تصبح.',
      virtueEn: 'A guardian from Allah stays with you until morning.',
    ),
    _ikhlas(3),
    _falaq(3),
    _nas(3),
    const Dhikr(
      text: 'اللهم قني عذابك يوم تبعث عبادك',
      source: 'أبو داود',
      count: 3,
    ),
    const Dhikr(text: 'سبحان الله', source: 'البخاري ومسلم', count: 33),
    const Dhikr(text: 'الحمد لله', source: 'البخاري ومسلم', count: 33),
    const Dhikr(text: 'الله أكبر', source: 'البخاري ومسلم', count: 34),
    const Dhikr(text: 'باسمك اللهم أموت وأحيا', source: 'البخاري'),
  ],
};

const String _ayatAlKursiText =
    '$_taawwudh\n'
    'الله لا إله إلا هو الحي القيوم، لا تأخذه سنة ولا نوم، له ما في '
    'السماوات وما في الأرض، من ذا الذي يشفع عنده إلا بإذنه، يعلم ما بين '
    'أيديهم وما خلفهم، ولا يحيطون بشيء من علمه إلا بما شاء، وسع كرسيه '
    'السماوات والأرض، ولا يئوده حفظهما، وهو العلي العظيم';
