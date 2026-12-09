import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show ListTile, NavigationBar, ScaffoldMessenger, ScaffoldMessengerState;
import 'package:nizam/app.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/platform/health_platform.dart';
import 'package:nizam/core/platform/system_colors.dart';
import 'package:nizam/core/platform/system_compass.dart';
import 'package:nizam/core/providers.dart';
import 'package:nizam/core/time/date_formatting.dart';
import 'package:nizam/features/health/presentation/health_screen.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';
import 'package:nizam/features/quran/data/mushaf.dart';
import 'package:nizam/features/quran/presentation/mushaf/mushaf_providers.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/features/settings/presentation/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_notification_gateway.dart';
import 'test_database.dart';

/// A small, cheap Android phone (360 × 800 dp). Tests run at this size by
/// default: a layout that fits here fits everywhere.
const Size lowEndPhone = Size(360, 800);

/// A typical mid-range phone (about 411 × 914 dp).
const Size midRangePhone = Size(411, 914);

/// Everything a widget test needs to poke at the running app.
class TestApp {
  TestApp(this.db, this.notifications);

  final AppDatabase db;
  final FakeNotificationGateway notifications;
}

/// Starts the whole app on top of an in-memory database, a fixed clock and a
/// fake notification gateway.
Future<TestApp> pumpNizamApp(
  WidgetTester tester, {
  required DateTime now,
  AppSettings settings = const AppSettings(),
  AppDatabase? database,
  int? wallpaperAccent,
  Size screen = lowEndPhone,
  Stream<CompassReading> Function(double, double)? compass,
  Mushaf? mushaf,
  HealthPlatform? health,
  FakeNotificationGateway? gateway,
  bool onboarded = true,
}) async {
  // Lay the app out on a phone-sized screen, drawn at 2 pixels per dp.
  tester.view.physicalSize = screen * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);

  await initializeDateFormatting();
  configureDateFormatting();
  SharedPreferences.setMockInitialValues({
    'app_settings': jsonEncode(settings.toJson()),
    'onboarding_done': onboarded,
  });
  final prefs = await SharedPreferences.getInstance();
  final db = database ?? createTestDatabase();
  final notifications = gateway ?? FakeNotificationGateway();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        notificationGatewayProvider.overrideWithValue(notifications),
        clockProvider.overrideWithValue(() => now),
        wallpaperAccentProvider.overrideWith((ref) => wallpaperAccent),
        if (compass != null) compassSourceProvider.overrideWithValue(compass),
        if (mushaf != null) mushafProvider.overrideWith((ref) async => mushaf),
        if (health != null) healthPlatformProvider.overrideWithValue(health),
      ],
      child: const NizamApp(),
    ),
  );
  await tester.pumpAndSettle();
  return TestApp(db, notifications);
}

/// Unmounts the app and closes [app]'s database. Call at the end of a test
/// so no timers or streams outlive it.
///
/// Widget tests run on a fake clock, so the short timers Drift starts while
/// its streams shut down only fire when the clock is advanced with `pump`.
Future<void> disposeNizamApp(WidgetTester tester, TestApp app) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 10));
  await app.db.close();
  await tester.pump(const Duration(milliseconds: 10));
}

/// Goes back one step (closes a sheet or a pushed page), as the Android
/// back button would.
///
/// The app keeps a navigator per tab inside the shell, so a pushed page lives
/// in the deepest navigator, not the root one. Popping the root there does
/// nothing and leaves the test on the page it meant to leave.
Future<void> goBack(WidgetTester tester) async {
  final navigators = find.byType(Navigator).evaluate().toList();
  for (final element in navigators.reversed) {
    final state = (element as StatefulElement).state as NavigatorState;
    if (state.canPop()) {
      state.pop();
      await tester.pumpAndSettle();
      return;
    }
  }
  await tester.pumpAndSettle();
}

/// Loads the real fonts (Cairo + Material icons) so that text renders as it
/// does on a phone instead of as placeholder boxes.
Future<void> loadAppFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(entry['family']! as String);
    for (final font in (entry['fonts']! as List).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

/// Scrolls the main list of the [page] widget type until [target] shows.
/// Needed on pages that hold more than one scrollable (a grid inside a
/// list, for example).
Future<void> scrollPageTo(
  WidgetTester tester,
  Type page,
  Finder target,
) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find
        .descendant(of: find.byType(page), matching: find.byType(Scrollable))
        .first,
  );
  await tester.pumpAndSettle();
}

/// Opens Settings, which is now reached from the gear at the top of Home.
Future<void> openSettings(WidgetTester tester) async {
  // Already open, perhaps under one of its own pages: go back to it.
  if (find.byType(SettingsScreen).evaluate().isNotEmpty) {
    for (var i = 0; i < 5; i++) {
      if (find.byType(SettingsScreen).hitTestable().evaluate().isNotEmpty) {
        return;
      }
      await goBack(tester);
    }
    return;
  }
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('الرئيسية'),
    ),
  );
  await tester.pumpAndSettle();
  final gear = find.byTooltip('الإعدادات');
  if (gear.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      gear,
      -300,
      scrollable: find
          .descendant(of: find.byType(HomeScreen), matching: find.byType(Scrollable))
          .first,
    );
  }
  // Built but scrolled out of view: bring it back before tapping.
  await tester.ensureVisible(gear);
  await tester.pumpAndSettle();
  await tester.tap(gear);
  await tester.pumpAndSettle();
}

/// Opens a section of the Health tab (food, activity, sleep, steps).
Future<void> openHealthSection(WidgetTester tester, String name) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text('صحتي')),
  );
  await tester.pumpAndSettle();
  // A snack bar at the bottom would take the tap.
  for (final messenger in tester.stateList<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger),
  )) {
    messenger.clearSnackBars();
  }
  await tester.pumpAndSettle();
  final tile = find.widgetWithText(ListTile, name);
  await scrollPageTo(tester, HealthScreen, tile);
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}
