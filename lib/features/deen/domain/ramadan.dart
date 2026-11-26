import 'dart:convert';

import '../../../core/time/hijri.dart';

const int ramadanMonth = 9;

bool isRamadan(HijriDate h) => h.month == ramadanMonth;

/// The hijri year of the Ramadan that is current or next to come.
int ramadanYearFor(HijriDate h) => h.month > ramadanMonth ? h.year + 1 : h.year;

/// Fasting and taraweeh ticks for one Ramadan (days 1-30).
class RamadanLog {
  const RamadanLog({
    required this.year,
    this.fasted = const {},
    this.taraweeh = const {},
  });

  final int year;
  final Set<int> fasted;
  final Set<int> taraweeh;

  RamadanLog toggleFast(int day) =>
      RamadanLog(year: year, fasted: _flip(fasted, day), taraweeh: taraweeh);

  RamadanLog toggleTaraweeh(int day) =>
      RamadanLog(year: year, fasted: fasted, taraweeh: _flip(taraweeh, day));

  static Set<int> _flip(Set<int> s, int day) =>
      s.contains(day) ? ({...s}..remove(day)) : {...s, day};

  String encode() => jsonEncode({
    'year': year,
    'fasted': fasted.toList()..sort(),
    'taraweeh': taraweeh.toList()..sort(),
  });

  static RamadanLog decode(String? raw, int year) {
    if (raw == null || raw.isEmpty) return RamadanLog(year: year);
    try {
      final json = jsonDecode(raw);
      if (json is! Map || json['year'] != year) return RamadanLog(year: year);
      Set<int> ints(Object? v) => v is List ? {...v.whereType<int>()} : <int>{};
      return RamadanLog(
        year: year,
        fasted: ints(json['fasted']),
        taraweeh: ints(json['taraweeh']),
      );
    } catch (_) {
      return RamadanLog(year: year);
    }
  }
}
