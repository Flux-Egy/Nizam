import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Remembers each day's life score (the latest value seen that day), so
/// the stats screen can compare days. A small map, so it lives in
/// SharedPreferences rather than the database.
class ScoreHistory {
  ScoreHistory(this._prefs);

  static const String _key = 'score_history';

  /// How many days are kept.
  static const int keepDays = 800;

  final SharedPreferences _prefs;

  Map<String, int> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, Object?>;
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          if (value is int) key: value,
      };
    } on Object {
      return {};
    }
  }

  /// Records [percent] for the day [dayKey], dropping the oldest days.
  Future<Map<String, int>> record(String dayKey, int percent) async {
    final scores = load()..[dayKey] = percent;
    final keys = scores.keys.toList()..sort();
    for (final old in keys.take((keys.length - keepDays).clamp(0, keys.length))) {
      scores.remove(old);
    }
    await _prefs.setString(_key, jsonEncode(scores));
    return scores;
  }
}
