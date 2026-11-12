import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:nizam/core/database/app_database.dart';

/// A fresh, empty database that lives only in memory for one test.
AppDatabase createTestDatabase() {
  // Some tests open two databases on purpose (e.g. backup → restore into
  // another one), which Drift would otherwise warn about.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}
