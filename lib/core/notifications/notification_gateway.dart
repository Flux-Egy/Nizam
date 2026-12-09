import 'package:flutter/foundation.dart';
/// The Android notification channels the app posts to. Users can mute each
/// one separately from the system settings.
enum NotificationChannel {
  tasks('nizam_tasks', 'المهام · Tasks', 'تذكير بمواعيد المهام'),
  habits('nizam_habits', 'العادات · Habits', 'تذكير يومي بالعادات'),
  prayers('nizam_prayers', 'الصلاة · Prayers', 'تنبيه بدخول وقت كل صلاة'),
  adhkar('nizam_adhkar', 'الأذكار · Adhkar', 'تذكير بأذكار الصباح والمساء'),
  focus('nizam_focus', 'المذاكرة · Focus', 'نهاية جلسة التركيز أو الراحة'),
  review(
    'nizam_review',
    'مراجعة اليوم · Daily review',
    'تذكير مسائي تراجع فيه يومك',
  ),
  fasting(
    'nizam_fasting',
    'الصيام · Fasting',
    'تذكير بصيام الاثنين والخميس والأيام البيض',
  ),
  study('nizam_study', 'الدراسة · Study', 'تذكير بالحصص وقرب الامتحانات'),
  health('nizam_health', 'الصحة · Health', 'تذكير بشرب المية وموعد النوم'),
  recovery('nizam_recovery', 'الإقلاع · Recovery', 'تذكير بوقت الخطر');

  const NotificationChannel(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;
}

/// A reminder the phone refused to schedule.
///
/// The user has to be told: a reminder he believes is set but will never
/// arrive is worse than one he knows is missing.
class ReminderFailure {
  const ReminderFailure({
    required this.channel,
    required this.at,
    required this.detail,
  });

  final NotificationChannel channel;
  final DateTime at;

  /// The platform's own words, for the report line in settings.
  final String detail;
}

/// Implemented by gateways that can say which reminders the phone refused.
///
/// Kept separate from [NotificationGateway] so the test and no-op gateways
/// stay one-liners; the settings page checks for it with `is`.
abstract interface class ReminderFailureReporter {
  /// One entry per channel that has a reminder the phone would not take.
  /// A later success on the same channel clears it.
  ValueListenable<Map<NotificationChannel, ReminderFailure>> get failures;
}

/// What the app needs from a notification system.
///
/// Feature code depends on this interface rather than on the plugin, so it
/// can run in unit tests (see [NoopNotificationGateway]) and so the plugin
/// can be swapped without touching the features.
///
/// Every scheduled notification carries a [payload] that is the in-app route
/// to open when it is tapped (for example `/tasks`). The same payload is used
/// to find and cancel a whole group of reminders.
abstract interface class NotificationGateway {
  /// Whether the user has allowed the app to post notifications.
  Future<bool> hasPermission();

  /// Shows the system permission prompts (notifications + exact alarms).
  /// Returns true when notifications are allowed afterwards.
  Future<bool> requestPermission();

  /// A one-off notification at [when] (local time). Ignored if [when] has
  /// already passed.
  Future<void> scheduleOnce({
    required int id,
    required NotificationChannel channel,
    required String title,
    required DateTime when,
    required String payload,
    String? body,
  });

  /// Repeats every day at [minutesOfDay] minutes after midnight.
  Future<void> scheduleDaily({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int minutesOfDay,
    required String payload,
    String? body,
  });

  /// Repeats every week on [weekday] (Monday = 1 … Sunday = 7).
  Future<void> scheduleWeekly({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int weekday,
    required int minutesOfDay,
    required String payload,
    String? body,
  });

  Future<void> cancel(int id);

  /// Cancels every pending notification whose payload starts with [prefix].
  Future<void> cancelByPayloadPrefix(String prefix);

  /// The ids of pending notifications whose payload starts with [prefix].
  /// Lets a scheduler change only what differs instead of cancelling and
  /// re-creating everything.
  Future<Set<int>> pendingIds(String prefix);
}

/// A gateway that does nothing. Used in tests and as a safe fallback when the
/// notification plugin fails to start.
class NoopNotificationGateway implements NotificationGateway {
  const NoopNotificationGateway();

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> scheduleOnce({
    required int id,
    required NotificationChannel channel,
    required String title,
    required DateTime when,
    required String payload,
    String? body,
  }) async {}

  @override
  Future<void> scheduleDaily({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int minutesOfDay,
    required String payload,
    String? body,
  }) async {}

  @override
  Future<void> scheduleWeekly({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int weekday,
    required int minutesOfDay,
    required String payload,
    String? body,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelByPayloadPrefix(String prefix) async {}

  @override
  Future<Set<int>> pendingIds(String prefix) async => const {};
}

/// Turns a string key into a stable, positive 31-bit notification id.
///
/// Android identifies notifications by int, while our rows use string ids.
/// `String.hashCode` is not guaranteed to be stable between app launches, so
/// this uses the FNV-1a hash instead.
int stableNotificationId(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
