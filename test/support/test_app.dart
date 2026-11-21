import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/app.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/platform/system_colors.dart';
import 'package:nizam/core/platform/system_compass.dart';
import 'package:nizam/core/providers.dart';
import 'package:nizam/core/time/date_formatting.dart';
import 'package:nizam/features/quran/data/mushaf.dart';
import 'package:nizam/features/quran/presentation/mushaf/mushaf_providers.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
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
  final notifications = FakeNotificationGateway();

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
Future<void> goBack(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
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
