import 'notification_gateway.dart';

/// A [NotificationGateway] that is usable straight away while the real one
/// is still starting up (loading the time-zone database and the plugin
/// takes a moment). Calls wait for it; if it fails to start, they do
/// nothing, so the app never depends on notifications working.
///
/// This lets `main()` show the first frame immediately instead of waiting.
class DeferredNotificationGateway implements NotificationGateway {
  DeferredNotificationGateway(Future<NotificationGateway?> starting)
    : _ready = starting.then(
        (g) => g ?? const NoopNotificationGateway(),
        onError: (Object _) => const NoopNotificationGateway(),
      );

  final Future<NotificationGateway> _ready;

  @override
  Future<bool> hasPermission() async => (await _ready).hasPermission();

  @override
  Future<bool> requestPermission() async =>
      (await _ready).requestPermission();

  @override
  Future<void> scheduleOnce({
    required int id,
    required NotificationChannel channel,
    required String title,
    required DateTime when,
    required String payload,
    String? body,
  }) async => (await _ready).scheduleOnce(
    id: id,
    channel: channel,
    title: title,
    when: when,
    payload: payload,
    body: body,
  );

  @override
  Future<void> scheduleDaily({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int minutesOfDay,
    required String payload,
    String? body,
  }) async => (await _ready).scheduleDaily(
    id: id,
    channel: channel,
    title: title,
    minutesOfDay: minutesOfDay,
    payload: payload,
    body: body,
  );

  @override
  Future<void> scheduleWeekly({
    required int id,
    required NotificationChannel channel,
    required String title,
    required int weekday,
    required int minutesOfDay,
    required String payload,
    String? body,
  }) async => (await _ready).scheduleWeekly(
    id: id,
    channel: channel,
    title: title,
    weekday: weekday,
    minutesOfDay: minutesOfDay,
    payload: payload,
    body: body,
  );

  @override
  Future<void> cancel(int id) async => (await _ready).cancel(id);

  @override
  Future<void> cancelByPayloadPrefix(String prefix) async =>
      (await _ready).cancelByPayloadPrefix(prefix);

  @override
  Future<Set<int>> pendingIds(String prefix) async =>
      (await _ready).pendingIds(prefix);
}
