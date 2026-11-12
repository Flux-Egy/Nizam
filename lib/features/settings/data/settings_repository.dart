import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

/// Reads and writes [AppSettings] as one JSON string in SharedPreferences.
class SettingsRepository {
  SettingsRepository(this._prefs);

  static const String _key = 'app_settings';

  final SharedPreferences _prefs;

  AppSettings load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      // Corrupt value: start again from the defaults.
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) =>
      _prefs.setString(_key, jsonEncode(settings.toJson()));
}
