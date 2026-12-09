import 'dart:ui' show ImageFilter;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/deen/presentation/deen_screen.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';
import 'package:nizam/core/theme/app_theme.dart';
import 'package:nizam/core/theme/nizam_theme.dart';
import 'package:nizam/core/theme/theme_options.dart';
import 'package:nizam/features/settings/data/settings_repository.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/features/settings/presentation/appearance_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/demo_data.dart';
import 'support/test_app.dart';

/// The settings as they are currently saved on "disk".
Future<AppSettings> _savedSettings() async =>
    SettingsRepository(await SharedPreferences.getInstance()).load();

ThemeData _themeOf(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first));

Future<void> _openAppearance(WidgetTester tester) async {
  await openSettings(tester);
  await tester.pumpAndSettle();
  await tester.tap(find.text('الثيم والألوان'));
  await tester.pumpAndSettle();
}

/// Scrolls the appearance screen until [target] is on screen.
Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    200,
    // The page's own list (the theme grid inside it is a scrollable too).
    scrollable: find
        .descendant(
          of: find.byType(AppearanceScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  // Every screen, in every theme, on a small 360 × 800 phone. A layout
  // overflow or a build error anywhere fails the test.
  group('all screens render on a low-end phone', () {
    for (final style in AppThemeStyle.values) {
      testWidgets(style.name, (tester) async {
        final app = await pumpNizamApp(
          tester,
          now: demoNow,
          database: await createDemoDatabase(),
          settings: AppSettings(
            themeStyle: style,
            displayName: 'عمر',
            prayerLocation: demoLocation,
          ),
        );
        expect(find.text('صباح الفل يا عمر'), findsOneWidget);
        expect(find.text('صلوات النهارده'), findsOneWidget);

        await tester.tap(find.text('المهام'));
        await tester.pumpAndSettle();
        for (final tab in ['الجاي', 'المصفوفة', 'خلصت', 'النهارده']) {
          await tester.tap(find.widgetWithText(Tab, tab));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('حل واجب الفيزياء'));
        await tester.pumpAndSettle();
        expect(find.text('تعديل المهمة'), findsOneWidget);
        await goBack(tester);

        await tester.tap(find.text('العادات'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('قراءة 10 صفحات'));
        await tester.pumpAndSettle();
        expect(find.text('السجل'), findsOneWidget);
        await goBack(tester);
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        expect(find.text('اقتراحات'), findsOneWidget);
        await goBack(tester);

        await tester.tap(find.text('العبادات'));
        await tester.pumpAndSettle();
        expect(find.text('الصلاة الجاية'), findsWidgets);
        await tester.tap(find.byTooltip('مواعيد الصلاة'));
        await tester.pumpAndSettle();
        expect(find.text('طريقة الحساب'), findsOneWidget);
        await goBack(tester);
        await scrollPageTo(tester, DeenScreen, find.text('آخر 7 أيام'));

        // Every module reachable from Home.
        await tester.tap(find.text('الرئيسية'));
        await tester.pumpAndSettle();
        for (final module in [
          'خطة اليوم',
          'المذاكرة',
          'الجيم',
          'الإحصائيات',
          'الإنجازات',
          'تقرير الشهر',
          'اليوميات',
          'الإقلاع',
        ]) {
          await scrollPageTo(tester, HomeScreen, find.text(module));
          await tester.tap(find.text(module));
          await tester.pumpAndSettle();
          expect(find.widgetWithText(AppBar, module), findsOneWidget);
          await goBack(tester);
        }
        // Food, sleep and activity now live in the Health tab.
        for (final section in ['الأكل والمية', 'النوم والمزاج', 'النشاط والجسم']) {
          await openHealthSection(tester, section);
          expect(find.widgetWithText(AppBar, section), findsOneWidget);
          await goBack(tester);
        }
        await openSettings(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.text('أهدافي').last);
        await tester.pumpAndSettle();
        expect(find.text('أهداف كل يوم'), findsOneWidget);
        await goBack(tester);

        await _openAppearance(tester);
        // Every theme is on offer, each with its own preview.
        for (final name in ['تلقائي', 'زجاجي', 'منتصف الليل', 'رملي']) {
          expect(find.text(name), findsWidgets);
        }
        await _scrollTo(tester, find.text('تقليل التمويه'));

        await disposeNizamApp(tester, app);
      });
    }
  });

  group('theme picker', () {
    final now = DateTime(2026, 1, 14, 10);

    testWidgets('tapping a theme applies and saves it at once', (tester) async {
      final app = await pumpNizamApp(tester, now: now);
      await _openAppearance(tester);
      expect(_themeOf(tester).brightness, Brightness.light);

      await tester.tap(find.text('منتصف الليل'));
      await tester.pumpAndSettle();

      expect(_themeOf(tester).colorScheme.surface, const Color(0xFF000000));
      expect((await _savedSettings()).themeStyle, AppThemeStyle.midnight);

      await disposeNizamApp(tester, app);
    });

    testWidgets('the switch between themes is animated', (tester) async {
      final app = await pumpNizamApp(
        tester,
        now: now,
        settings: const AppSettings(themeStyle: AppThemeStyle.classicLight),
      );
      await _openAppearance(tester);
      final before = _themeOf(tester).colorScheme.surface;

      await tester.tap(find.text('منتصف الليل'));
      await tester.pump(); // Starts the animation.
      await tester.pump(const Duration(milliseconds: 200));
      final during = _themeOf(tester).colorScheme.surface;
      await tester.pumpAndSettle();
      final after = _themeOf(tester).colorScheme.surface;

      // Part-way through, the colour is somewhere between the two themes.
      expect(during, isNot(before));
      expect(during, isNot(after));
      expect(after, const Color(0xFF000000));

      await disposeNizamApp(tester, app);
    });

    testWidgets('picking an accent recolours the app', (tester) async {
      final app = await pumpNizamApp(
        tester,
        now: now,
        settings: const AppSettings(themeStyle: AppThemeStyle.classicLight),
      );
      await _openAppearance(tester);
      final before = _themeOf(tester).colorScheme.primary;

      // Tap the red swatch (found by its colour).
      final red = find.byWidgetPredicate(
        (w) =>
            w is AnimatedContainer &&
            (w.decoration as BoxDecoration?)?.color == const Color(0xFFE53935),
      );
      await _scrollTo(tester, red);
      await tester.tap(red);
      await tester.pumpAndSettle();

      expect((await _savedSettings()).accent, 0xFFE53935);
      expect(_themeOf(tester).colorScheme.primary, isNot(before));

      // The first dot (marked with a sparkle) goes back to the theme's own.
      await tester.ensureVisible(find.byIcon(Icons.auto_awesome_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.auto_awesome_rounded));
      await tester.pumpAndSettle();
      expect((await _savedSettings()).accent, isNull);
      expect(_themeOf(tester).colorScheme.primary, before);

      await disposeNizamApp(tester, app);
    });

    testWidgets('Material You is offered only when the phone supports it', (
      tester,
    ) async {
      // No wallpaper colours (Android 11 or older): the switch is disabled.
      var app = await pumpNizamApp(tester, now: now);
      await _openAppearance(tester);
      await _scrollTo(tester, find.text('ألوان خلفية الموبايل'));
      expect(find.text('متاحة على أندرويد 12 وأحدث'), findsOneWidget);
      final disabled = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'ألوان خلفية الموبايل'),
      );
      expect(disabled.onChanged, isNull);
      await disposeNizamApp(tester, app);

      // With wallpaper colours: switching it on takes the accent from them.
      app = await pumpNizamApp(
        tester,
        now: now,
        wallpaperAccent: 0xFFD81B60,
        settings: const AppSettings(themeStyle: AppThemeStyle.midnight),
      );
      await _openAppearance(tester);
      await _scrollTo(tester, find.text('ألوان خلفية الموبايل'));
      await tester.tap(find.text('ألوان خلفية الموبايل'));
      await tester.pumpAndSettle();

      expect((await _savedSettings()).useWallpaperColors, isTrue);
      // The app now looks exactly as if that accent had been picked by hand.
      expect(
        _themeOf(tester).colorScheme.primary,
        AppTheme.build(
          const ThemeConfig(style: AppThemeStyle.midnight, accent: 0xFFD81B60),
        ).colorScheme.primary,
      );
      expect(
        _themeOf(tester).colorScheme.primary,
        isNot(
          AppTheme.build(const ThemeConfig(style: AppThemeStyle.midnight))
              .colorScheme
              .primary,
        ),
      );
      await disposeNizamApp(tester, app);
    });

    testWidgets('choosing a font changes the text', (tester) async {
      final app = await pumpNizamApp(tester, now: now);
      await _openAppearance(tester);
      await _scrollTo(tester, find.text('Tajawal'));
      await tester.tap(find.text('Tajawal'));
      await tester.pumpAndSettle();

      expect((await _savedSettings()).font, AppFont.tajawal);
      expect(_themeOf(tester).textTheme.bodyLarge!.fontFamily, 'Tajawal');
      await disposeNizamApp(tester, app);
    });
  });

  group('Glass', () {
    Finder blurs() => find.byWidgetPredicate(
      (w) => w is BackdropFilter && w.filter is ImageFilter,
    );

    testWidgets('cards are frosted with a shared backdrop', (tester) async {
      final app = await pumpNizamApp(
        tester,
        now: demoNow,
        database: await createDemoDatabase(),
        settings: const AppSettings(themeStyle: AppThemeStyle.glass),
      );
      expect(blurs(), findsWidgets);
      // The blurred cards share one backdrop layer, which is what keeps the
      // effect affordable on slower phones.
      expect(find.byType(BackdropGroup), findsWidgets);
      expect(
        find.descendant(of: find.byType(BackdropGroup), matching: blurs()),
        findsWidgets,
      );
      expect(
        find.descendant(of: find.byType(BackdropGroup), matching: blurs()),
        findsNWidgets(blurs().evaluate().length),
      );
      await disposeNizamApp(tester, app);
    });

    testWidgets('"reduce blur" removes every blur', (tester) async {
      final app = await pumpNizamApp(
        tester,
        now: demoNow,
        database: await createDemoDatabase(),
        settings: const AppSettings(themeStyle: AppThemeStyle.glass),
      );
      await _openAppearance(tester);
      await _scrollTo(tester, find.text('تقليل التمويه'));
      await tester.tap(find.text('تقليل التمويه'));
      await tester.pumpAndSettle();

      expect((await _savedSettings()).reduceBlur, isTrue);
      expect(blurs(), findsNothing);
      // Appearance, then Settings (a page of its own above the tabs).
      await goBack(tester);
      await goBack(tester);
      await tester.tap(find.text('الرئيسية'));
      await tester.pumpAndSettle();
      expect(blurs(), findsNothing);
      // Still the Glass theme, just without the live blur.
      expect(
        _themeOf(tester).extension<NizamDecor>()!.background,
        BackgroundKind.mesh,
      );
      await disposeNizamApp(tester, app);
    });

    testWidgets('other themes never blur', (tester) async {
      for (final style in [
        AppThemeStyle.classicDark,
        AppThemeStyle.sand,
        AppThemeStyle.rose,
        AppThemeStyle.sunset,
      ]) {
        final app = await pumpNizamApp(
          tester,
          now: demoNow,
          database: await createDemoDatabase(),
          settings: AppSettings(themeStyle: style),
        );
        expect(blurs(), findsNothing, reason: style.name);
        await disposeNizamApp(tester, app);
      }
    });
  });

  testWidgets('the picker previews match what a theme really looks like', (
    tester,
  ) async {
    final app = await pumpNizamApp(
      tester,
      now: DateTime(2026, 1, 14, 10),
      settings: const AppSettings(accent: 0xFF8E24AA),
    );
    await _openAppearance(tester);

    // The Ocean preview is drawn with the Ocean theme, using the accent the
    // user already picked.
    final preview = Theme.of(tester.element(find.text('المحيط')));
    final real = AppTheme.build(
      const ThemeConfig(style: AppThemeStyle.ocean, accent: 0xFF8E24AA),
    );
    expect(preview.colorScheme.primary, real.colorScheme.primary);
    expect(preview.colorScheme.surface, real.colorScheme.surface);

    await disposeNizamApp(tester, app);
  });
}
