// Renders the README screenshots with demo data. It is a tool rather than a
// test, so it lives outside test/ and only runs when asked for:
//
//   flutter test tool/screenshots_test.dart --update-goldens
//
// The images are written to docs/screenshots/ at 360 × 800 dp, the size of a
// small budget Android phone.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/app.dart';
import 'package:nizam/core/platform/system_compass.dart';
import 'package:nizam/features/deen/presentation/deen_screen.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';
import 'package:nizam/features/quran/data/mushaf.dart';
import 'package:nizam/core/theme/theme_options.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

import '../test/support/demo_data.dart';
import '../test/support/test_app.dart';

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  // Let photos (exercise images) finish decoding, which happens outside
  // the test's fake clock.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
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

late Mushaf _mushaf;

Future<TestApp> _start(WidgetTester tester, AppSettings settings) async =>
    pumpNizamApp(
      tester,
      now: demoNow,
      database: await createDemoDatabase(),
      settings: settings,
      mushaf: _mushaf,
      // A phone held 20° off the Qibla.
      compass: (_, _) => Stream.value(
        const CompassReading(heading: 116, accuracy: 3),
      ),
    );

/// Demo settings with every module switched on.
AppSettings _full(AppThemeStyle style, {String language = 'ar'}) =>
    AppSettings(
      displayName: language == 'ar' ? 'عمر' : 'Omar',
      languageCode: language,
      themeStyle: style,
      prayerLocation: demoLocation,
      quranDailyPages: 4,
      studyDailyMinutes: 120,
      waterTargetGlasses: 8,
      calorieTarget: 2400,
      proteinTarget: 120,
    );

/// Opens a module from the grid at the bottom of Home.
Future<void> _openModule(WidgetTester tester, String name) async {
  await tester.tap(find.text('الرئيسية'));
  await tester.pumpAndSettle();
  await scrollPageTo(tester, HomeScreen, find.text(name));
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    _mushaf = await Mushaf.load(rootBundle);
  });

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

      await openSettings(tester);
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
    AppThemeStyle.glassLight,
    AppThemeStyle.midnight,
    AppThemeStyle.sand,
    AppThemeStyle.ocean,
    AppThemeStyle.rose,
    AppThemeStyle.lavender,
    AppThemeStyle.forest,
    AppThemeStyle.mocha,
    AppThemeStyle.nord,
    AppThemeStyle.sunset,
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

  // Phases 2 to 5, every screen, in a light and a dark theme.
  for (final style in [AppThemeStyle.classicLight, AppThemeStyle.midnight]) {
    testWidgets('modules: ${style.name}', (tester) {
      return _withRealShadows(() async {
        final app = await _start(tester, _full(style));
        final tag = style.name;
        await _shot(tester, 'm_${tag}_home');
        await scrollPageTo(tester, HomeScreen, find.text('أقسامك'));
        await _shot(tester, 'm_${tag}_home_bottom');

        await tester.tap(find.text('العبادات'));
        await _shot(tester, 'm_${tag}_deen');
        await scrollPageTo(tester, DeenScreen, find.text('اتجاه القبلة'));
        await tester.ensureVisible(find.text('اتجاه القبلة'));
        await _shot(tester, 'm_${tag}_deen_bottom');
        await tester.tap(find.text('اتجاه القبلة'));
        await _shot(tester, 'm_${tag}_qibla');
        await goBack(tester);
        await scrollPageTo(tester, DeenScreen, find.text('أذكار الصباح'));
        await tester.ensureVisible(find.text('أذكار الصباح'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('أذكار الصباح'));
        await _shot(tester, 'm_${tag}_adhkar');
        await goBack(tester);
        await scrollPageTo(tester, DeenScreen, find.text('وِردي من القرآن'));
        await tester.ensureVisible(find.text('وِردي من القرآن'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('وِردي من القرآن'));
        await _shot(tester, 'm_${tag}_quran');
        await goBack(tester);

        for (final (module, name) in [
          ('خطة اليوم', 'planner'),
          ('المذاكرة', 'study'),
          ('الجيم', 'gym'),
          ('الإحصائيات', 'stats'),
          ('الإنجازات', 'achievements'),
          ('تقرير الشهر', 'report'),
          ('اليوميات', 'diary'),
        ]) {
          await _openModule(tester, module);
          await _shot(tester, 'm_${tag}_$name');
          await goBack(tester);
        }

        // The Health tab and its sections.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('صحتي'),
          ),
        );
        await _shot(tester, 'm_${tag}_health');
        for (final (section, name) in [
          ('الأكل والمية', 'nutrition'),
          ('النوم والمزاج', 'sleep'),
          ('النشاط والجسم', 'body'),
          ('الخطوات', 'steps'),
        ]) {
          await openHealthSection(tester, section);
          await _shot(tester, 'm_${tag}_$name');
          await goBack(tester);
        }

        // The mushaf: the index, a page in Arabic, then with translation.
        await tester.tap(find.text('العبادات'));
        await tester.pumpAndSettle();
        await scrollPageTo(tester, DeenScreen, find.text('افتح المصحف'));
        await tester.ensureVisible(find.text('افتح المصحف'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('افتح المصحف'));
        await _shot(tester, 'm_${tag}_mushaf_both');
        await tester.tap(find.byTooltip('عربي / ترجمة'));
        await _shot(tester, 'm_${tag}_mushaf_english');
        await tester.tap(find.byTooltip('عربي / ترجمة'));
        await _shot(tester, 'm_${tag}_mushaf_arabic');
        await goBack(tester);

        // The workout editor with a template, and the exercise library.
        await _openModule(tester, 'الجيم');
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text('كاليسثنكس (عقلة وضغط ومتوازي)'));
        await _shot(tester, 'm_${tag}_workout_editor');
        await goBack(tester);
        await tester.tap(find.byTooltip('مكتبة التمارين'));
        await _shot(tester, 'm_${tag}_exercise_library');
        await tester.tap(find.text('عقلة'));
        await _shot(tester, 'm_${tag}_exercise_page');
        await goBack(tester);
        await goBack(tester);
        await goBack(tester);

        await _openModule(tester, 'المذاكرة');
        await tester.tap(find.byType(FloatingActionButton));
        await _shot(tester, 'm_${tag}_focus');
        await goBack(tester);
        await goBack(tester);

        await openSettings(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('أهدافي').last);
        await _shot(tester, 'm_${tag}_goals');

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
