import 'package:nizam/core/notifications/notification_gateway.dart';

/// One reminder the app asked the system to schedule.
class ScheduledNotification {
  ScheduledNotification({
    required this.id,
    required this.channel,
    required this.title,
    required this.payload,
    this.body,
    this.when,
    this.minutesOfDay,
    this.weekday,
  });

  final int id;
  final NotificationChannel channel;
  final String title;
  final String payload;
  final String? body;

  /// Set for one-off notifications.
  final DateTime? when;

  /// Set for repeating notifications.
  final int? minutesOfDay;
  final int? weekday;
}

/// Records what would have been scheduled, so tests can assert on it.
class FakeNotificationGateway implements NotificationGateway {
  final Map<int, ScheduledNotification> scheduled = {};
  bool permissionGranted = true;

  List<ScheduledNotification> get all => scheduled.values.toList();

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleOnce({
    required int id,
    required NotificationChannel channel,
    required String title,
    required DateTime when,
    required String payload,
    String? body,
  }) async {
    scheduled[id] = ScheduledNotification(
      id: id,
      channel: channel,
      title: title,
      body: body,
      payload: payload,
      when: when,
    );
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int minutesOfDay,
    required String payload,
    String? body,
  }) async {
    scheduled[id] = ScheduledNotification(
      id: id,
      channel: channel,
      title: title,
      body: body,
      payload: payload,
      minutesOfDay: minutesOfDay,
    );
  }

  @override
  Future<void> scheduleWeekly({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int weekday,
    required int minutesOfDay,
    required String payload,
    String? body,
  }) async {
    scheduled[id] = ScheduledNotification(
      id: id,
      channel: channel,
      title: title,
      body: body,
      payload: payload,
      minutesOfDay: minutesOfDay,
      weekday: weekday,
    );
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);

  @override
  Future<Set<int>> pendingIds(String prefix) async => {
    for (final n in scheduled.values)
      if (n.payload.startsWith(prefix)) n.id,
  };

  @override
  Future<void> cancelByPayloadPrefix(String prefix) async =>
      scheduled.removeWhere((_, n) => n.payload.startsWith(prefix));
}
