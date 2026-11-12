import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/local_notification_service.dart';
import 'core/notifications/notification_gateway.dart';
import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/time/date_formatting.dart';

/// App entry point: start the services the app needs, then show the UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting();
  configureDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  // Notifications are a nice-to-have: if the plugin cannot start, the app
  // still runs, just without reminders.
  NotificationGateway notifications = const NoopNotificationGateway();
  String? launchRoute;
  final service = LocalNotificationService();
  try {
    launchRoute = await service.init();
    notifications = service;
  } on Object catch (error) {
    debugPrint('Notifications unavailable: $error');
  }

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      notificationGatewayProvider.overrideWithValue(notifications),
      launchRouteProvider.overrideWithValue(launchRoute),
    ],
  );
  // Tapping a notification while the app is open jumps to its screen.
  service.onTap = (route) => container.read(appRouterProvider).go(route);

  runApp(
    UncontrolledProviderScope(container: container, child: const NizamApp()),
  );
}
