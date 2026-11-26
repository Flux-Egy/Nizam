import 'habit.dart';

/// A ready-made habit the user can add with one tap.
class HabitSuggestion {
  const HabitSuggestion({
    required this.nameAr,
    required this.nameEn,
    required this.iconKey,
    required this.colorValue,
    this.kind = HabitKind.good,
    this.frequency = HabitFrequency.daily,
    this.timesPerWeek = 3,
    this.reminderMinutes,
  });

  final String nameAr;
  final String nameEn;
  final String iconKey;
  final int colorValue;
  final HabitKind kind;
  final HabitFrequency frequency;
  final int timesPerWeek;

  /// Suggested reminder time (minutes after midnight), if any.
  final int? reminderMinutes;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

/// Starter habits tuned for a student's day.
const List<HabitSuggestion> habitSuggestions = [
  HabitSuggestion(
    nameAr: 'النوم قبل 12',
    nameEn: 'Sleep before 12',
    iconKey: 'bedtime',
    colorValue: 0xFF5C6BC0,
    reminderMinutes: 23 * 60 + 15,
  ),
  HabitSuggestion(
    nameAr: 'الصحيان لصلاة الفجر',
    nameEn: 'Wake up for Fajr',
    iconKey: 'sunrise',
    colorValue: 0xFFFFA000,
  ),
  HabitSuggestion(
    nameAr: 'قراءة 10 صفحات',
    nameEn: 'Read 10 pages',
    iconKey: 'book',
    colorValue: 0xFF00897B,
    reminderMinutes: 21 * 60,
  ),
  HabitSuggestion(
    nameAr: 'من غير موبايل أول ساعة',
    nameEn: 'No phone in the first hour',
    iconKey: 'phone_off',
    colorValue: 0xFFF4511E,
  ),
  HabitSuggestion(
    nameAr: 'شرب 2 لتر مية',
    nameEn: 'Drink 2L of water',
    iconKey: 'water',
    colorValue: 0xFF1E88E5,
  ),
  HabitSuggestion(
    nameAr: 'أذكار الصباح والمساء',
    nameEn: 'Morning & evening adhkar',
    iconKey: 'sparkle',
    colorValue: 0xFF43A047,
  ),
  HabitSuggestion(
    nameAr: 'ورد القرآن',
    nameEn: 'Daily Quran wird',
    iconKey: 'quran',
    colorValue: 0xFF0E8A6E,
  ),
  HabitSuggestion(
    nameAr: 'مذاكرة ساعتين',
    nameEn: 'Study for 2 hours',
    iconKey: 'school',
    colorValue: 0xFF8E24AA,
    reminderMinutes: 17 * 60,
  ),
  HabitSuggestion(
    nameAr: 'تمرين',
    nameEn: 'Workout',
    iconKey: 'dumbbell',
    colorValue: 0xFFE53935,
    frequency: HabitFrequency.timesPerWeek,
    timesPerWeek: 4,
  ),
  HabitSuggestion(
    nameAr: 'مشي 20 دقيقة',
    nameEn: 'Walk for 20 minutes',
    iconKey: 'walk',
    colorValue: 0xFF7CB342,
  ),
  HabitSuggestion(
    nameAr: 'ترتيب السرير والأوضة',
    nameEn: 'Tidy bed and room',
    iconKey: 'home',
    colorValue: 0xFF6D4C41,
  ),
  HabitSuggestion(
    nameAr: 'السهر على الموبايل',
    nameEn: 'Late-night phone scrolling',
    iconKey: 'phone',
    colorValue: 0xFF546E7A,
    kind: HabitKind.bad,
  ),
  HabitSuggestion(
    nameAr: 'المشروبات الغازية',
    nameEn: 'Fizzy drinks',
    iconKey: 'soda',
    colorValue: 0xFFD81B60,
    kind: HabitKind.bad,
  ),
  HabitSuggestion(
    nameAr: 'الأكل السريع',
    nameEn: 'Fast food',
    iconKey: 'fastfood',
    colorValue: 0xFFFB8C00,
    kind: HabitKind.bad,
  ),
  HabitSuggestion(
    nameAr: 'تضييع الوقت على السوشيال ميديا',
    nameEn: 'Wasting time on social media',
    iconKey: 'social',
    colorValue: 0xFF3949AB,
    kind: HabitKind.bad,
  ),
];

/// Which suggestion icons go well with a habit icon the user already has.
const Map<String, List<String>> _complements = {
  'dumbbell': ['water', 'bedtime', 'walk'],
  'walk': ['water', 'dumbbell'],
  'school': ['bedtime', 'water', 'phone_off', 'walk'],
  'book': ['phone_off', 'bedtime'],
  'quran': ['sparkle', 'sunrise'],
  'sparkle': ['quran', 'sunrise'],
  'sunrise': ['bedtime', 'quran', 'sparkle'],
  'bedtime': ['sunrise', 'phone_off'],
  'water': ['walk', 'dumbbell'],
  'phone': ['book', 'phone_off', 'bedtime'],
  'social': ['school', 'book', 'phone_off'],
  'soda': ['water', 'walk'],
  'fastfood': ['water', 'dumbbell'],
  'home': ['school', 'sparkle'],
};

/// The suggestions ordered for someone who already tracks habits with the
/// icons in [ownedIconKeys]: habits they already have are dropped and the
/// ones that complement what they have come first.
List<HabitSuggestion> complementarySuggestions(Iterable<String> ownedIconKeys) {
  final owned = ownedIconKeys.toSet();
  final wanted = <String>[for (final key in owned) ...?_complements[key]];
  int score(HabitSuggestion s) {
    final count = wanted.where((k) => k == s.iconKey).length;
    return -count;
  }

  final rest = habitSuggestions
      .where((s) => !owned.contains(s.iconKey))
      .toList();
  // Stable sort: equal scores keep their original order.
  final indexed = [for (var i = 0; i < rest.length; i++) (i, rest[i])];
  indexed.sort((a, b) {
    final c = score(a.$2).compareTo(score(b.$2));
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}
