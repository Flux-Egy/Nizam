import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/core/theme/app_theme.dart';
import 'package:nizam/core/theme/contrast.dart';
import 'package:nizam/core/theme/nizam_theme.dart';
import 'package:nizam/core/theme/theme_options.dart';
import 'package:nizam/features/habits/presentation/habit_visuals.dart';

/// Accents the themes must cope with: every colour in the picker, plus
/// awkward ones a wallpaper ("Material You") could produce.
const List<int?> _accents = [
  null, // the theme's own accent
  ...accentChoices,
  0xFFFFFF00, // pure yellow
  0xFF0000FF, // pure blue
  0xFFFF00FF, // magenta
  0xFFFFFFFF, // white
  0xFF000000, // black
  0xFF808080, // grey
  0xFF39FF14, // neon green
];

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

void main() {
  group('Contrast', () {
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);

    test('matches the WCAG reference values', () {
      expect(Contrast.ratio(white, black), closeTo(21, 0.01));
      expect(Contrast.ratio(white, white), closeTo(1, 0.001));
      // #767676 on white is the classic "just passes AA" grey.
      expect(
        Contrast.ratio(const Color(0xFF767676), white),
        closeTo(4.54, 0.01),
      );
    });

    test('ensure leaves passing colours alone and fixes failing ones', () {
      const navy = Color(0xFF10204A);
      expect(Contrast.ensure(navy, [white]), navy);

      const paleYellow = Color(0xFFFFF59D);
      final fixed = Contrast.ensure(paleYellow, [white]);
      expect(fixed, isNot(paleYellow));
      expect(Contrast.ratio(fixed, white), greaterThanOrEqualTo(4.5));
    });

    test('ensure works against several backgrounds at once', () {
      final surfaces = [const Color(0xFF101010), const Color(0xFF303030)];
      final fixed = Contrast.ensure(const Color(0xFF444444), surfaces);
      for (final surface in surfaces) {
        expect(Contrast.ratio(fixed, surface), greaterThanOrEqualTo(4.5));
      }
    });

    test('onColor always finds a readable ink', () {
      for (var grey = 0; grey <= 255; grey += 5) {
        final fill = Color.fromARGB(255, grey, grey, grey);
        expect(
          Contrast.ratio(Contrast.onColor(fill), fill),
          greaterThanOrEqualTo(4.5),
          reason: 'on ${_hex(fill)}',
        );
      }
    });

    test('capLuminance darkens only when needed', () {
      const dark = Color(0xFF101030);
      expect(Contrast.capLuminance(dark, 0.07), dark);
      final capped = Contrast.capLuminance(const Color(0xFFFF66CC), 0.07);
      expect(Contrast.luminance(capped), lessThanOrEqualTo(0.07));
    });

    test('composite blends a translucent colour over a background', () {
      expect(Contrast.composite(white.withValues(alpha: 0), black), black);
      final half = Contrast.composite(white.withValues(alpha: 0.5), black);
      expect(half.r, closeTo(0.5, 0.01));
      expect(half.a, 1);
    });
  });

  group('every theme keeps text at 4.5:1 or better', () {
    for (final style in AppThemeStyle.values) {
      for (final brightness in Brightness.values) {
        // Only "system" changes with the phone's light/dark setting.
        if (style != AppThemeStyle.system && brightness == Brightness.dark) {
          continue;
        }
        test('${style.name} (${brightness.name})', () {
          for (final accent in _accents) {
            for (final reduceBlur in [false, true]) {
              final theme = AppTheme.build(
                ThemeConfig(
                  style: style,
                  accent: accent,
                  reduceBlur: reduceBlur,
                ),
                platformBrightness: brightness,
              );
              _expectReadable(
                theme,
                '${style.name}, accent '
                '${accent?.toRadixString(16) ?? 'default'}',
              );
            }
          }
        });
      }
    }
  });

  group('theme characteristics', () {
    ThemeData build(AppThemeStyle style, {bool reduceBlur = false}) =>
        AppTheme.build(ThemeConfig(style: style, reduceBlur: reduceBlur));

    test('Midnight is true black', () {
      final theme = build(AppThemeStyle.midnight);
      expect(theme.colorScheme.surface, const Color(0xFF000000));
      expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(theme.brightness, Brightness.dark);
    });

    test('Midnight shows the accent at full strength', () {
      final theme = AppTheme.build(
        const ThemeConfig(style: AppThemeStyle.midnight, accent: 0xFF00F5A0),
      );
      expect(theme.colorScheme.primary, const Color(0xFF00F5A0));
    });

    test('only the Glass themes blur, and "reduce blur" switches it off', () {
      const glassy = {AppThemeStyle.glass, AppThemeStyle.glassLight};
      for (final style in AppThemeStyle.values) {
        final decor = build(style).extension<NizamDecor>()!;
        expect(decor.hasBlur, glassy.contains(style), reason: style.name);
        // Liquid Glass: rim light and a floating tab bar.
        expect(decor.hasSpecular, glassy.contains(style), reason: style.name);
        expect(decor.floatingNav, glassy.contains(style), reason: style.name);
      }
      final reduced = build(AppThemeStyle.glass, reduceBlur: true);
      expect(reduced.extension<NizamDecor>()!.hasBlur, isFalse);
      // The cards stay translucent either way.
      expect(reduced.extension<NizamDecor>()!.cardColor.a, lessThan(1));
    });

    test('Glass keeps its background dark whatever the accent', () {
      for (final accent in _accents) {
        final decor = AppTheme.build(
          ThemeConfig(style: AppThemeStyle.glass, accent: accent),
        ).extension<NizamDecor>()!;
        expect(decor.background, BackgroundKind.mesh);
        for (final color in decor.backgroundColors) {
          expect(
            Contrast.luminance(color),
            lessThanOrEqualTo(0.0501),
            reason: 'mesh colour ${_hex(color)} for accent $accent',
          );
        }
      }
    });

    test('each theme paints the expected kind of background', () {
      BackgroundKind kind(AppThemeStyle style) =>
          build(style).extension<NizamDecor>()!.background;
      expect(kind(AppThemeStyle.classicLight), BackgroundKind.solid);
      expect(kind(AppThemeStyle.classicDark), BackgroundKind.solid);
      expect(kind(AppThemeStyle.midnight), BackgroundKind.solid);
      expect(kind(AppThemeStyle.glass), BackgroundKind.mesh);
      expect(kind(AppThemeStyle.sand), BackgroundKind.pattern);
      expect(kind(AppThemeStyle.ocean), BackgroundKind.gradient);
    });

    test('the corner style sets the card radius', () {
      final round = AppTheme.build(
        const ThemeConfig(style: AppThemeStyle.rose, cornerRadius: 30),
      );
      expect(round.extension<NizamDecor>()!.cardRadius, 30);
    });

    test('new themes report the right brightness', () {
      for (final style in [
        AppThemeStyle.glassLight,
        AppThemeStyle.rose,
        AppThemeStyle.lavender,
      ]) {
        expect(build(style).brightness, Brightness.light, reason: style.name);
      }
      for (final style in [
        AppThemeStyle.forest,
        AppThemeStyle.mocha,
        AppThemeStyle.nord,
        AppThemeStyle.sunset,
      ]) {
        expect(build(style).brightness, Brightness.dark, reason: style.name);
      }
    });

    test('light and dark themes report the right brightness', () {
      expect(build(AppThemeStyle.classicLight).brightness, Brightness.light);
      expect(build(AppThemeStyle.sand).brightness, Brightness.light);
      expect(build(AppThemeStyle.classicDark).brightness, Brightness.dark);
      expect(build(AppThemeStyle.glass).brightness, Brightness.dark);
      expect(build(AppThemeStyle.ocean).brightness, Brightness.dark);
    });

    test('"system" follows the phone', () {
      const config = ThemeConfig();
      expect(AppTheme.build(config).brightness, Brightness.light);
      expect(
        AppTheme.build(config, platformBrightness: Brightness.dark).brightness,
        Brightness.dark,
      );
    });

    test('the accent changes the primary colour', () {
      for (final style in AppThemeStyle.values) {
        final blue = AppTheme.build(
          ThemeConfig(style: style, accent: 0xFF1E88E5),
        );
        final red = AppTheme.build(
          ThemeConfig(style: style, accent: 0xFFE53935),
        );
        expect(
          blue.colorScheme.primary,
          isNot(red.colorScheme.primary),
          reason: style.name,
        );
      }
    });

    test('the chosen font is applied', () {
      for (final font in AppFont.values) {
        final theme = AppTheme.build(ThemeConfig(font: font));
        expect(theme.textTheme.bodyMedium!.fontFamily, font.family);
        expect(theme.textTheme.titleLarge!.fontFamily, font.family);
      }
    });

    test('themes can be blended, for the animated switch', () {
      final themes = [for (final style in AppThemeStyle.values) build(style)];
      for (final from in themes) {
        for (final to in themes) {
          final halfway = ThemeData.lerp(from, to, 0.5);
          expect(halfway.extension<NizamColors>(), isNotNull);
          expect(halfway.extension<NizamDecor>(), isNotNull);
        }
      }
    });

    test('identical configs reuse the built theme', () {
      const config = ThemeConfig(style: AppThemeStyle.ocean);
      expect(identical(AppTheme.build(config), AppTheme.build(config)), isTrue);
    });
  });
}

/// Checks every text/background pairing the app uses in [theme].
void _expectReadable(ThemeData theme, String label) {
  final scheme = theme.colorScheme;
  final colors = theme.extension<NizamColors>()!;
  final decor = theme.extension<NizamDecor>()!;

  void check(String what, Color foreground, Color background) {
    final ratio = Contrast.ratio(foreground, background);
    expect(
      ratio,
      greaterThanOrEqualTo(4.5),
      reason:
          '$label: $what is ${ratio.toStringAsFixed(2)}:1 '
          '(${_hex(foreground)} on ${_hex(background)})',
    );
  }

  // The page itself, with a card (and its sheen) and the bottom bar on top.
  // For Glass these are the translucent composites over each mesh colour.
  final backgrounds = <Color>{
    ...colors.surfaces,
    for (final page in decor.backgroundColors) ...[
      page,
      Contrast.composite(
        decor.cardHighlight,
        Contrast.composite(decor.cardColor, page),
      ),
      Contrast.composite(decor.barColor, page),
      Contrast.composite(decor.patternColor, page),
    ],
  };

  for (final background in backgrounds) {
    check('onSurface', scheme.onSurface, background);
    check('onSurfaceVariant', scheme.onSurfaceVariant, background);
    check('primary as text', scheme.primary, background);
    check('secondary as text', scheme.secondary, background);
    check('error as text', scheme.error, background);
    for (final (name, color) in [
      ('red', colors.red),
      ('orange', colors.orange),
      ('amber', colors.amber),
      ('green', colors.green),
      ('blue', colors.blue),
      ('purple', colors.purple),
      ('brown', colors.brown),
      ('slate', colors.slate),
    ]) {
      check('palette $name', color, background);
    }
    // Colours the user picks for habits are adjusted before use as text.
    for (final argb in habitColors) {
      check('habit colour', colors.readable(Color(argb)), background);
    }
  }

  // Labels on filled shapes.
  check('onPrimary', scheme.onPrimary, scheme.primary);
  check('onPrimary on tertiary', scheme.onPrimary, scheme.tertiary);
  check(
    'onPrimary mid-gradient',
    scheme.onPrimary,
    Color.lerp(scheme.primary, scheme.tertiary, 0.5)!,
  );
  check(
    'onPrimaryContainer',
    scheme.onPrimaryContainer,
    scheme.primaryContainer,
  );
  check('onSecondary', scheme.onSecondary, scheme.secondary);
  check(
    'onSecondaryContainer',
    scheme.onSecondaryContainer,
    scheme.secondaryContainer,
  );
  check(
    'onTertiaryContainer',
    scheme.onTertiaryContainer,
    scheme.tertiaryContainer,
  );
  check('onError', scheme.onError, scheme.error);
  check('onErrorContainer', scheme.onErrorContainer, scheme.errorContainer);
  check('snackbar', scheme.onInverseSurface, scheme.inverseSurface);

  // The highlighted (quote) card.
  for (final page in decor.backgroundColors) {
    check(
      'accent card',
      decor.onAccentCard,
      Contrast.composite(
        decor.cardHighlight,
        Contrast.composite(decor.accentCardColor, page),
      ),
    );
  }

  // A tick drawn on any solid palette colour.
  for (final fill in [colors.red, colors.green, colors.blue, scheme.primary]) {
    check('ink on fill', colors.onFill(fill), fill);
  }
}
