import 'dart:convert';

import '../../../core/time/day.dart';

/// A ready-made 30-day challenge.
class ThirtyDayPreset {
  const ThirtyDayPreset(this.key, this.nameAr, this.nameEn);

  final String key;
  final String nameAr;
  final String nameEn;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

const List<ThirtyDayPreset> thirtyDayPresets = [
  ThirtyDayPreset(
    'fajr',
    'صلاة الفجر في وقتها 30 يوم',
    'Fajr on time for 30 days',
  ),
  ThirtyDayPreset('quran', 'صفحة قرآن كل يوم', 'A page of Quran every day'),
  ThirtyDayPreset('water', 'شرب المية كل يوم', 'Drink enough water every day'),
  ThirtyDayPreset('study', 'ساعة مذاكرة كل يوم', 'An hour of study every day'),
  ThirtyDayPreset('move', 'تمرين أو مشي كل يوم', 'Exercise or walk every day'),
  ThirtyDayPreset('sleep', 'نوم بدري كل يوم', 'Early to bed every day'),
  ThirtyDayPreset(
    'phone',
    'من غير سوشيال ميديا بالليل',
    'No social media at night',
  ),
];

/// A 30-day challenge: one tick a day for thirty days from [startDay].
class ThirtyDayChallenge {
  const ThirtyDayChallenge({
    required this.id,
    required this.presetKey,
    required this.title,
    required this.startDay,
    this.doneDays = const {},
  });

  static const int length = 30;

  /// Days of progress that earn a badge.
  static const List<int> milestones = [7, 14, 21, 30];

  final String id;
  final String presetKey;
  final String title;

  /// `yyyy-MM-dd`.
  final String startDay;

  /// Ticked days, `yyyy-MM-dd`.
  final Set<String> doneDays;

  DateTime get start => parseDayKey(startDay);

  /// The last day of the challenge.
  DateTime get end => addDays(start, length - 1);

  /// 1 to 30 while it runs; 0 before it starts; above 30 once it is over.
  int dayNumber(DateTime today) => daysBetween(start, dateOnly(today)) + 1;

  /// Whether [today] is past the 30th day.
  bool isOver(DateTime today) => dayNumber(today) > length;

  int get completed => doneDays.length;

  bool get isComplete => completed >= length;

  /// Milestones (7, 14, 21, 30) reached so far.
  List<int> get badges => [
    for (final m in milestones)
      if (completed >= m) m,
  ];

  /// Consecutive ticked days up to today (or yesterday if today is open).
  int streak(DateTime today) {
    var cursor = dateOnly(today);
    if (!doneDays.contains(dayKey(cursor))) cursor = addDays(cursor, -1);
    var run = 0;
    while (doneDays.contains(dayKey(cursor))) {
      run++;
      cursor = addDays(cursor, -1);
    }
    return run;
  }

  /// Ticks or unticks [day]. Days outside the 30 are ignored.
  ThirtyDayChallenge toggle(DateTime day) {
    final n = dayNumber(day);
    if (n < 1 || n > length) return this;
    final key = dayKey(day);
    final next = {...doneDays};
    if (!next.remove(key)) next.add(key);
    return copyWith(doneDays: next);
  }

  ThirtyDayChallenge copyWith({Set<String>? doneDays}) => ThirtyDayChallenge(
    id: id,
    presetKey: presetKey,
    title: title,
    startDay: startDay,
    doneDays: doneDays ?? this.doneDays,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'presetKey': presetKey,
    'title': title,
    'startDay': startDay,
    'doneDays': doneDays.toList()..sort(),
  };

  static ThirtyDayChallenge? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final title = json['title'];
    final start = json['startDay'];
    if (id is! String || title is! String || start is! String) return null;
    if (DateTime.tryParse(start) == null) return null;
    return ThirtyDayChallenge(
      id: id,
      presetKey: json['presetKey'] is String ? json['presetKey'] as String : '',
      title: title,
      startDay: start,
      doneDays: switch (json['doneDays']) {
        final List<Object?> l => {...l.whereType<String>()},
        _ => const {},
      },
    );
  }

  static String encodeAll(List<ThirtyDayChallenge> all) =>
      jsonEncode([for (final c in all) c.toJson()]);

  static List<ThirtyDayChallenge> decodeAll(String? raw) {
    if (raw == null) return const [];
    try {
      final data = jsonDecode(raw);
      if (data is! List) return const [];
      return [
        for (final item in data) ?fromJson(item),
      ];
    } on FormatException {
      return const [];
    }
  }
}
