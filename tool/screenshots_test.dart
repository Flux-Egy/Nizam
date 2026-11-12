// Renders the README screenshots with demo data. It is a tool rather than a
// test, so it lives outside test/ and only runs when asked for:
//
//   flutter test tool/screenshots_test.dart --update-goldens
//
// The images are written to docs/screenshots/ at 360 × 800 dp, the size of a
// small budget Android phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/app.dart';
import 'package:nizam/core/theme/theme_options.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

import '../test/support/demo_data.dart';
import '../test/support/test_app.dart';

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(NizamApp),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );
}

/// Runs [body] with real shadows. Tests normally draw shadows as solid
/// blocks, which would look wrong in a screenshot.
Future<void> _withRealShadows(Future<void> Function() body) async {
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    debugDisableShadows = true;
  }
}

Future<TestApp> _start(WidgetTester tester, AppSettings settings) async =>
    pumpNizamApp(
      tester,
      now: demoNow,
      database: await createDemoDatabase(),
      settings: settings,
    );

void main() {
  setUpAll(loadAppFonts);

  testWidgets('every screen, classic light', (tester) {
    return _withRealShadows(() async {
      final app = await _start(
        tester,
        const AppSettings(
          displayName: 'عمر',
          themeStyle: AppThemeStyle.classicLight,
        ),
      );
      await _shot(tester, 'home');

      await tester.tap(find.text('المهام'));
      await _shot(tester, 'tasks_today');

      await tester.tap(find.widgetWithText(Tab, 'الجاي'));
      await _shot(tester, 'tasks_upcoming');

      await tester.tap(find.widgetWithText(Tab, 'المصفوفة'));
      await _shot(tester, 'tasks_matrix');

      await tester.tap(find.widgetWithText(Tab, 'النهارده'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حل واجب الفيزياء'));
      await _shot(tester, 'task_editor');
      await goBack(tester);

      await tester.tap(find.text('العادات'));
      await _shot(tester, 'habits');

      await tester.tap(find.text('قراءة 10 صفحات'));
      await _shot(tester, 'habit_detail');
      await goBack(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await _shot(tester, 'habit_editor');
      await goBack(tester);

      await tester.tap(find.text('الإعدادات'));
      await _shot(tester, 'settings');

      await tester.tap(find.text('الثيم والألوان'));
      await _shot(tester, 'appearance');

      await disposeNizamApp(tester, app);
    });
  });

  // Three screens in each of the other themes.
  for (final style in [
    AppThemeStyle.classicDark,
    AppThemeStyle.glass,
    AppThemeStyle.midnight,
    AppThemeStyle.sand,
    AppThemeStyle.ocean,
  ]) {
    testWidgets('theme: ${style.name}', (tester) {
      return _withRealShadows(() async {
        final app = await _start(
          tester,
          AppSettings(displayName: 'عمر', themeStyle: style),
        );
        await _shot(tester, 'theme_${style.name}_home');

        await tester.tap(find.text('المهام'));
        await _shot(tester, 'theme_${style.name}_tasks');

        await tester.tap(find.text('العادات'));
        await _shot(tester, 'theme_${style.name}_habits');

        await disposeNizamApp(tester, app);
      });
    });
  }

  testWidgets('an accent colour on Glass and Midnight', (tester) {
    return _withRealShadows(() async {
      for (final (style, accent) in [
        (AppThemeStyle.glass, 0xFFD81B60),
        (AppThemeStyle.midnight, 0xFF00ACC1),
      ]) {
        final app = await _start(
          tester,
          AppSettings(displayName: 'عمر', themeStyle: style, accent: accent),
        );
        await _shot(tester, 'theme_${style.name}_accent');
        await disposeNizamApp(tester, app);
      }
    });
  });

  testWidgets('fonts', (tester) {
    return _withRealShadows(() async {
      for (final font in [AppFont.tajawal, AppFont.plex]) {
        final app = await _start(
          tester,
          AppSettings(
            displayName: 'عمر',
            themeStyle: AppThemeStyle.classicLight,
            font: font,
          ),
        );
        await _shot(tester, 'font_${font.name}');
        await disposeNizamApp(tester, app);
      }
    });
  });

  testWidgets('English', (tester) {
    return _withRealShadows(() async {
      final app = await _start(
        tester,
        const AppSettings(
          displayName: 'Omar',
          languageCode: 'en',
          themeStyle: AppThemeStyle.classicLight,
        ),
      );
      await _shot(tester, 'home_en');
      await disposeNizamApp(tester, app);
    });
  });
}
