import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Why a backup file could not be restored.
enum BackupError {
  /// Not JSON, or not a Nizam backup.
  invalidFile,

  /// Written by a newer version of the app than this one.
  newerVersion,
}

class BackupException implements Exception {
  const BackupException(this.error);

  final BackupError error;

  @override
  String toString() => 'BackupException(${error.name})';
}

/// What a successful restore brought back.
class RestoreResult {
  const RestoreResult({required this.rowCount, required this.settings});

  /// Total number of rows written.
  final int rowCount;

  /// The settings stored in the backup (empty if it had none).
  final Map<String, Object?> settings;
}

/// Exports the whole local database to JSON and restores it again.
///
/// The service is deliberately generic: it walks over every table Drift
/// knows about and copies the raw rows. Tables added by later versions of
/// the app are therefore included automatically, with no extra code.
class BackupService {
  BackupService(this._db);

  /// Version of the JSON layout itself (not of the database schema).
  static const int formatVersion = 1;
  static const String _appId = 'nizam';

  final AppDatabase _db;

  /// Serialises all tables plus [settings] into a JSON document.
  Future<String> exportJson({
    required Map<String, Object?> settings,
    DateTime? now,
  }) async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _db.allTables) {
      final name = table.actualTableName;
      final rows = await _db.customSelect('SELECT * FROM "$name"').get();
      tables[name] = [for (final row in rows) row.data];
    }
    return const JsonEncoder.withIndent('  ').convert({
      'app': _appId,
      'format': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'settings': settings,
      'tables': tables,
    });
  }

  /// Replaces the contents of the database with the backup in [json].
  ///
  /// The restore runs in a single transaction: either everything is restored
  /// or, on any error, the existing data is left exactly as it was.
  ///
  /// Throws a [BackupException] when the file is not a usable backup.
  Future<RestoreResult> restoreJson(String json) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      throw const BackupException(BackupError.invalidFile);
    }
    if (decoded is! Map<String, Object?> ||
        decoded['app'] != _appId ||
        decoded['format'] is! int ||
        decoded['schemaVersion'] is! int ||
        decoded['tables'] is! Map<String, Object?>) {
      throw const BackupException(BackupError.invalidFile);
    }
    if ((decoded['format']! as int) > formatVersion ||
        (decoded['schemaVersion']! as int) > _db.schemaVersion) {
      throw const BackupException(BackupError.newerVersion);
    }
    final tables = decoded['tables']! as Map<String, Object?>;

    var rowCount = 0;
    await _db.transaction(() async {
      // Check foreign keys once at commit instead of per statement, so the
      // order in which tables are cleared and refilled does not matter.
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');

      for (final table in _db.allTables) {
        await _db.customUpdate(
          'DELETE FROM "${table.actualTableName}"',
          updates: {table},
          updateKind: UpdateKind.delete,
        );
      }

      for (final table in _db.allTables) {
        final rows = tables[table.actualTableName];
        if (rows is! List) continue;
        // Only columns that exist in this version are written. Column names
        // come from the schema, never from the file, so a crafted backup
        // cannot inject SQL.
        final known = table.$columns.map((c) => c.name).toSet();

        for (final row in rows) {
          if (row is! Map<String, Object?>) {
            throw const BackupException(BackupError.invalidFile);
          }
          final columns = row.keys.where(known.contains).toList();
          if (columns.isEmpty) continue;
          final names = columns.map((c) => '"$c"').join(', ');
          final marks = List.filled(columns.length, '?').join(', ');
          await _db.customInsert(
            'INSERT OR REPLACE INTO "${table.actualTableName}" ($names) '
            'VALUES ($marks)',
            variables: [
              for (final column in columns)
                // Restored rows count as local changes, so the next sync
                // uploads them.
                Variable<Object>(column == 'is_dirty' ? 1 : row[column]),
            ],
            updates: {table},
          );
          rowCount++;
        }
      }
    });

    return RestoreResult(
      rowCount: rowCount,
      settings: switch (decoded['settings']) {
        final Map<String, Object?> settings => settings,
        _ => const {},
      },
    );
  }
}
