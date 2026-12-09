import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup/backup_service.dart';
import 'backup/export_service.dart';
import 'database/app_database.dart';
import 'notifications/notification_gateway.dart';
import 'time/day.dart';

/// App-wide singletons, exposed as Riverpod providers so any feature can
/// depend on them and tests can swap them for fakes.

/// Loaded once in `main()` and injected with an override.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);

/// The local SQLite database.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.defaults();
  ref.onDispose(db.close);
  return db;
});

/// Local notifications. `main()` overrides this with the real plugin-backed
/// service; the default does nothing, which is what tests want.
final notificationGatewayProvider = Provider<NotificationGateway>(
  (ref) => const NoopNotificationGateway(),
);

/// Reminders the phone refused to schedule, when the gateway can report them.
final reminderFailuresProvider =
    Provider<ValueListenable<Map<NotificationChannel, ReminderFailure>>>((ref) {
      final gateway = ref.watch(notificationGatewayProvider);
      // The test and no-op gateways do not report failures; the real one does.
      if (gateway is ReminderFailureReporter) {
        return (gateway as ReminderFailureReporter).failures;
      }
      return _noReminderFailures;
    });

final ValueNotifier<Map<NotificationChannel, ReminderFailure>>
_noReminderFailures = ValueNotifier(const {});

/// The route of the notification that launched the app, if any.
final launchRouteProvider = Provider<String?>((ref) => null);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);

final exportServiceProvider = Provider<ExportService>(
  (ref) => ExportService(ref.watch(appDatabaseProvider)),
);

/// Source of "now". Tests override it to pin the date.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today's date at local midnight.
///
/// It refreshes itself when the day rolls over, so every screen that watches
/// it (today's tasks, habit ticks, the life score…) resets at midnight
/// without the user having to restart the app.
final todayProvider = NotifierProvider<TodayNotifier, DateTime>(
  TodayNotifier.new,
);

class TodayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = ref.watch(clockProvider)();
    final today = dateOnly(now);
    final untilMidnight = addDays(today, 1).difference(now);
    final timer = Timer(
      untilMidnight + const Duration(seconds: 1),
      ref.invalidateSelf,
    );
    ref.onDispose(timer.cancel);
    return today;
  }

  /// Re-reads the clock, e.g. when the app returns from the background.
  void refresh() {
    final today = dateOnly(ref.read(clockProvider)());
    if (today != state) ref.invalidateSelf();
  }
}
