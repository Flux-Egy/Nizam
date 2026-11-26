import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/notifications/deferred_notification_gateway.dart';
import 'core/notifications/local_notification_service.dart';
import 'core/notifications/notification_gateway.dart';
import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/time/date_formatting.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/presentation/settings_controller.dart';
import 'features/tasks/presentation/task_providers.dart';
import 'l10n/l10n.dart';
import 'features/settings/presentation/about_screen.dart';

/// App entry point: start the services the app needs, then show the UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerBundledLicences();

  await initializeDateFormatting();
  configureDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  // Notifications are a nice-to-have: they start in the background (the
  // time-zone database takes a moment to load) so the first screen shows
  // straight away. Until then, and if they fail to start, reminder calls
  // simply wait or do nothing.
  final service = LocalNotificationService()
    ..isQuiet = (minutes) => SettingsRepository(prefs).load().isQuietAt(minutes);
  final launch = Completer<String?>();
  final started = service.init().then<NotificationGateway?>(
    (route) {
      launch.complete(route);
      return service;
    },
    onError: (Object error) {
      debugPrint('Notifications unavailable: $error');
      launch.complete(null);
      return null;
    },
  );

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      notificationGatewayProvider.overrideWithValue(
        DeferredNotificationGateway(started),
      ),
    ],
  );
  // Tapping a notification while the app is open jumps to its screen…
  service.onTap = (route) => container.read(appRouterProvider).go(route);
  // …and so does opening the app from one.
  launch.future.then((route) {
    if (route != null) container.read(appRouterProvider).go(route);
  });

  service.onQuickAdd = (title) =>
      container.read(taskControllerProvider).quickAdd(title);
  started.then((gateway) {
    if (gateway == null) return;
    container.listen<bool>(
      settingsProvider.select((s) => s.quickAddNotification),
      (_, on) {
        final l10n = container.read(l10nProvider);
        service.setQuickAdd(
          on,
          title: l10n.quickAddNotifTitle,
          hint: l10n.quickAddNotifHint,
          button: l10n.quickAddNotifButton,
        );
      },
      fireImmediately: true,
    );
  });

  runApp(
    UncontrolledProviderScope(container: container, child: const NizamApp()),
  );
}
