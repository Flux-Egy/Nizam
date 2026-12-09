// Cheap guards for the two things that quietly break an installed app:
// a table with no upgrade step (the update crashes on an old phone) and a
// translation that drifts from the other language.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';

import '../support/test_database.dart';

/// The tables that existed in schema version 1, created by `createAll`.
const _version1Tables = {'Tasks', 'Subtasks', 'Habits', 'HabitLogs'};

void main() {
  test('every table added after version 1 has an upgrade step', () {
    final source = File('lib/core/database/app_database.dart').readAsStringSync();
    final start = source.indexOf('onUpgrade:');
    expect(start, greaterThan(0), reason: 'no onUpgrade block found');
    final upgrade = source.substring(start);

    final db = createTestDatabase();
    addTearDown(db.close);

    final missing = <String>[];
    for (final table in db.allTables) {
      // The generated class is `$PrayerLogsTable`; the migration calls the
      // getter, `m.createTable(prayerLogs)`.
      final name = table.runtimeType
          .toString()
          .replaceFirst(r'$', '')
          .replaceFirst('Table', '');
      if (_version1Tables.contains(name)) continue;
      final getter = name[0].toLowerCase() + name.substring(1);
      if (!upgrade.contains('createTable($getter)')) missing.add(getter);
    }
    expect(
      missing,
      isEmpty,
      reason: 'these tables have no createTable step in onUpgrade: $missing',
    );
  });

  test('Arabic and English carry the same keys', () {
    Map<String, Object?> load(String path) =>
        (jsonDecode(File(path).readAsStringSync()) as Map)
            .cast<String, Object?>();

    Set<String> keys(Map<String, Object?> arb) => {
      for (final key in arb.keys)
        if (!key.startsWith('@')) key,
    };

    final ar = keys(load('lib/l10n/app_ar.arb'));
    final en = keys(load('lib/l10n/app_en.arb'));
    expect(ar.difference(en), isEmpty, reason: 'missing in English');
    expect(en.difference(ar), isEmpty, reason: 'missing in Arabic');
  });

  test('Arabic strings use western digits, as the rest of the app does', () {
    final arb = jsonDecode(
      File('lib/l10n/app_ar.arb').readAsStringSync(),
    ) as Map<String, Object?>;
    final arabicIndic = RegExp('[٠-٩]');
    final offenders = [
      for (final MapEntry(:key, :value) in arb.entries)
        if (!key.startsWith('@') && value is String && arabicIndic.hasMatch(value))
          key,
    ];
    expect(offenders, isEmpty, reason: 'Arabic-Indic digits in: $offenders');
  });
}
