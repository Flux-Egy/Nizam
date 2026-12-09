import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'notification_gateway.dart';

/// [NotificationGateway] backed by `flutter_local_notifications`.
///
/// Notifications are scheduled with the Android alarm manager, so they fire
/// with no internet and even when the app is closed. They are re-registered
/// automatically after a reboot (see the receivers in AndroidManifest.xml).
class LocalNotificationService
    implements NotificationGateway, ReminderFailureReporter {
  LocalNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Called with the notification's payload (an in-app route) when the user
  /// taps a notification while the app is running.
  void Function(String route)? onTap;

  /// Called with the text typed into the quick-add notification.
  void Function(String title)? onQuickAdd;

  static const int quickAddId = 7201;

  final ValueNotifier<Map<NotificationChannel, ReminderFailure>> _failures =
      ValueNotifier(const {});

  @override
  ValueListenable<Map<NotificationChannel, ReminderFailure>> get failures =>
      _failures;

  void _recordFailure(NotificationChannel channel, Object error) {
    _failures.value = {
      ..._failures.value,
      channel: ReminderFailure(
        channel: channel,
        at: DateTime.now(),
        detail: '$error',
      ),
    };
  }

  void _clearFailure(NotificationChannel channel) {
    if (!_failures.value.containsKey(channel)) return;
    _failures.value = {
      for (final entry in _failures.value.entries)
        if (entry.key != channel) entry.key: entry.value,
    };
  }
  static const String quickAddAction = 'quick_add';

  /// Shows or removes the persistent "add a task" notification.
  Future<void> setQuickAdd(
    bool enabled, {
    required String title,
    required String hint,
    required String button,
  }) async {
    try {
      if (!enabled) {
        await _plugin.cancel(id: quickAddId);
        return;
      }
      await _plugin.show(
        id: quickAddId,
        title: title,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'nizam_quick_add',
            'إضافة سريعة · Quick add',
            channelDescription: 'إضافة مهمة من الإشعار',
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            playSound: false,
            enableVibration: false,
            actions: [
              AndroidNotificationAction(
                quickAddAction,
                button,
                showsUserInterface: true,
                inputs: [AndroidNotificationActionInput(label: hint)],
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      debugPrint('Could not show quick-add notification: $error');
    }
  }

  /// Tells whether a reminder at this minute of the day should arrive
  /// silently (quiet hours). Read at scheduling time.
  bool Function(int minutesOfDay)? isQuiet;

  /// Sets up time zones and the plugin. Must be awaited before scheduling.
  ///
  /// Returns the route of the notification that launched the app, if the app
  /// was opened by tapping one.
  Future<String?> init() async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Unknown zone name: fall back to Egypt, the app's home market.
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_nizam'),
        // iOS: ask for permission only when the user turns reminders on
        // (see requestPermission), not at first launch.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.actionId == quickAddAction) {
          final text = response.input?.trim() ?? '';
          if (text.isNotEmpty) onQuickAdd?.call(text);
          return;
        }
        final route = response.payload;
        if (route != null && route.isNotEmpty) onTap?.call(route);
      },
    );

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      return launch!.notificationResponse?.payload;
    }
    return null;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> hasPermission() async {
    final ios = _ios;
    if (ios != null) {
      return (await ios.checkPermissions())?.isEnabled ?? false;
    }
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    final ios = _ios;
    if (ios != null) {
      return await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    final android = _android;
    if (android == null) return false;
    _exactCache = null;
    final granted = await android.requestNotificationsPermission() ?? false;
    // Exact alarms make reminders fire on the minute. If the user declines,
    // [_scheduleMode] falls back to inexact delivery.
    if (granted && !(await android.canScheduleExactNotifications() ?? false)) {
      await android.requestExactAlarmsPermission();
    }
    return granted;
  }

  @override
  Future<void> scheduleOnce({
    required int id,
    required NotificationChannel channel,
    required String title,
    required DateTime when,
    required String payload,
    String? body,
  }) async {
    final date = tz.TZDateTime.from(when, tz.local);
    if (!date.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _schedule(id, channel, title, body, payload, date, null);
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
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minutesOfDay ~/ 60,
      minutesOfDay % 60,
    );
    if (!date.isAfter(now)) date = date.add(const Duration(days: 1));
    await _schedule(
      id,
      channel,
      title,
      body,
      payload,
      date,
      DateTimeComponents.time,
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
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minutesOfDay ~/ 60,
      minutesOfDay % 60,
    );
    while (date.weekday != weekday || !date.isAfter(now)) {
      date = date.add(const Duration(days: 1));
    }
    await _schedule(
      id,
      channel,
      title,
      body,
      payload,
      date,
      DateTimeComponents.dayOfWeekAndTime,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<Set<int>> pendingIds(String prefix) async => {
    for (final request in await _plugin.pendingNotificationRequests())
      if (request.payload?.startsWith(prefix) ?? false) request.id,
  };

  @override
  Future<void> cancelByPayloadPrefix(String prefix) async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.payload?.startsWith(prefix) ?? false) {
        await _plugin.cancel(id: request.id);
      }
    }
  }

  Future<void> _schedule(
    int id,
    NotificationChannel channel,
    String title,
    String? body,
    String payload,
    tz.TZDateTime date,
    DateTimeComponents? repeat,
  ) async {
    // Quiet hours are for reminders the app chose; prayers and the risky-hour
    // nudge are minutes the person picked themselves, and silencing them is
    // the same as never scheduling them.
    final quiet =
        channel != NotificationChannel.prayers &&
        channel != NotificationChannel.recovery &&
        (isQuiet?.call(date.hour * 60 + date.minute) ?? false);
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        payload: payload,
        scheduledDate: date,
        matchDateTimeComponents: repeat,
        androidScheduleMode: await _scheduleMode(),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            // Android fixes a channel's sound when it is first created, so
            // quiet reminders live in a parallel silent channel.
            quiet ? '${channel.id}_quiet' : channel.id,
            quiet ? '${channel.label} (هادئ · Quiet)' : channel.label,
            channelDescription: channel.description,
            importance: quiet ? Importance.low : Importance.high,
            priority: quiet ? Priority.low : Priority.high,
            playSound: !quiet,
            enableVibration: !quiet,
            category: AndroidNotificationCategory.reminder,
          ),
          iOS: DarwinNotificationDetails(presentSound: !quiet),
        ),
      );
      _clearFailure(channel);
    } catch (error) {
      // A reminder that cannot be scheduled must never crash the action that
      // triggered it (saving a task, ticking a habit…). It is remembered
      // instead, and the settings page says so.
      debugPrint('Could not schedule notification $id: $error');
      _recordFailure(channel, error);
    }
  }

  /// Exact delivery when the user allowed exact alarms, otherwise the system
  /// may delay the notification by a few minutes to save battery.
  ///
  /// Asking Android is a round trip to the platform, so the answer is kept
  /// for a minute: scheduling a week of prayer alerts asks once, not 50
  /// times.
  Future<AndroidScheduleMode> _scheduleMode() async {
    final now = DateTime.now();
    final cached = _exactCache;
    if (cached != null && now.difference(cached.$1) < const Duration(minutes: 1)) {
      return cached.$2;
    }
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    _exactCache = (now, mode);
    return mode;
  }

  (DateTime, AndroidScheduleMode)? _exactCache;
}
