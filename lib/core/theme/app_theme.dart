import 'package:material_ui/material_ui.dart';

import 'contrast.dart';
import 'page_transitions.dart';
import 'nizam_theme.dart';
import 'theme_options.dart';

/// Builds the [ThemeData] for each of the app's looks.
///
/// Every theme goes through the same pipeline:
///
/// 1. A Material 3 colour scheme is generated from the accent colour.
/// 2. The theme's own surfaces (true black, beige, deep blue…) replace the
///    generated ones.
/// 3. [_enforceContrast] nudges any text colour that would fall below
///    4.5:1 on those surfaces. This is what makes *any* accent colour safe,
///    including ones read from the user's wallpaper.
abstract final class AppTheme {
  /// Nizam's brand emerald, also the default accent of the classic themes.
  static const Color brand = Color(0xFF0E8A6E);

  /// The accent each theme uses when the user has not picked one.
  static const Map<AppThemeStyle, int> defaultAccents = {
    AppThemeStyle.system: 0xFF0E8A6E,
    AppThemeStyle.classicLight: 0xFF0E8A6E,
    AppThemeStyle.classicDark: 0xFF0E8A6E,
    AppThemeStyle.glass: 0xFF7C6CFF,
    AppThemeStyle.midnight: 0xFF00F5A0,
    AppThemeStyle.sand: 0xFFA5562B,
    AppThemeStyle.ocean: 0xFF22D3EE,
    AppThemeStyle.glassLight: 0xFF5B6CFF,
    AppThemeStyle.rose: 0xFFD6457A,
    AppThemeStyle.lavender: 0xFF7C5CFF,
    AppThemeStyle.forest: 0xFF4CAF7A,
    AppThemeStyle.mocha: 0xFFC8875A,
    AppThemeStyle.nord: 0xFF88C0D0,
    AppThemeStyle.sunset: 0xFFFF7A45,
  };

  /// The selectable themes, in the order the picker shows them.
  static const List<AppThemeStyle> pickerOrder = [
    AppThemeStyle.system,
    AppThemeStyle.classicLight,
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
  ];

  /// Builds the theme for [config]. [platformBrightness] only matters for
  /// [AppThemeStyle.system], which follows the phone's light/dark setting.
  static ThemeData build(
    ThemeConfig config, {
    Brightness platformBrightness = Brightness.light,
  }) {
    // Building a theme is not free and the theme picker asks for all of
    // them on every frame of its previews, so remember recent results.
    final key = (config, platformBrightness);
    final cached = _cache.remove(key);
    final theme = cached ?? _build(config, platformBrightness);
    _cache[key] = theme; // Re-insert so the map stays in most-recent order.
    if (_cache.length > 24) _cache.remove(_cache.keys.first);
    return theme;
  }

  static final Map<(ThemeConfig, Brightness), ThemeData> _cache = {};

  static ThemeData _build(ThemeConfig config, Brightness platformBrightness) {
    final style = switch (config.style) {
      AppThemeStyle.system =>
        platformBrightness == Brightness.dark
            ? AppThemeStyle.classicDark
            : AppThemeStyle.classicLight,
      final other => other,
    };
    final seed = Color(config.accent ?? defaultAccents[config.style]!);
    final look = switch (style) {
      AppThemeStyle.glass => _glass(seed, config.reduceBlur),
      AppThemeStyle.midnight => _midnight(seed),
      AppThemeStyle.sand => _sand(seed),
      AppThemeStyle.ocean => _ocean(seed),
      AppThemeStyle.glassLight => _glassLight(seed, config.reduceBlur),
      AppThemeStyle.rose => _rose(seed),
      AppThemeStyle.lavender => _lavender(seed),
      AppThemeStyle.forest => _forest(seed),
      AppThemeStyle.mocha => _mocha(seed),
      AppThemeStyle.nord => _nord(seed),
      AppThemeStyle.sunset => _sunset(seed),
      AppThemeStyle.classicDark => _classic(seed, Brightness.dark),
      _ => _classic(seed, Brightness.light),
    };
    return _assemble(look, config);
  }

  // ── The looks ─────────────────────────────────────────────────────────────

  static _Look _classic(Color seed, Brightness brightness) {
    final base = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final surfaces = _surfacesOf(base);
    final scheme = _enforceContrast(base, surfaces);
    return _Look(
      scheme: scheme,
      textSurfaces: surfaces,
      decor: NizamDecor(
        background: BackgroundKind.solid,
        backgroundColors: [scheme.surface],
        patternColor: scheme.surface,
        cardColor: scheme.surfaceContainerLow,
        cardBorder: scheme.surfaceContainerLow,
        cardHighlight: scheme.surfaceContainerLow.withValues(alpha: 0),
        accentCardColor: scheme.secondaryContainer,
        onAccentCard: scheme.onSecondaryContainer,
        barColor: scheme.surfaceContainer,
        glow: scheme.shadow.withValues(alpha: 0),
        blurSigma: 0,
      ),
    );
  }

  /// Liquid Glass (dark). Light text on deeply frosted, translucent cards
  /// with a bright rim of light along their edges, floating over a dark
  /// gradient mesh; the tab bar floats too.
  ///
  /// Readability does not depend on what happens to be behind a card: the
  /// mesh colours are capped to a low luminance, and the text colours are
  /// then checked against the brightest thing a card can end up over.
  static _Look _glass(Color seed, bool reduceBlur) {
    const white = Color(0xFFFFFFFF);
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );

    // Deep blobs in the accent's hues. The cap keeps even a neon accent from
    // producing a blob that light text could not sit on.
    const maxBlobLuminance = 0.05;
    final mesh = <Color>[
      const Color(0xFF080B1F),
      const Color(0xFF120E33),
      Contrast.capLuminance(base.primaryContainer, maxBlobLuminance),
      Contrast.capLuminance(base.tertiaryContainer, maxBlobLuminance),
      Contrast.capLuminance(
        Color.lerp(base.primaryContainer, const Color(0xFF7A1F6B), 0.6)!,
        maxBlobLuminance,
      ),
      Contrast.capLuminance(
        Color.lerp(base.secondaryContainer, const Color(0xFF1D3A8A), 0.6)!,
        maxBlobLuminance,
      ),
    ];

    final card = white.withValues(alpha: 0.10);
    final accentCard = white.withValues(alpha: 0.16);
    final highlight = white.withValues(alpha: 0.08);

    final withSurfaces = base.copyWith(
      surface: const Color(0xFF0D1030),
      surfaceContainerLowest: const Color(0xFF080B1F),
      surfaceContainerLow: const Color(0xFF12163A),
      surfaceContainer: const Color(0xFF171B42),
      surfaceContainerHigh: const Color(0xFF1D214C),
      surfaceContainerHighest: const Color(0xFF242958),
      onSurface: const Color(0xFFF5F6FC),
      onSurfaceVariant: const Color(0xFFD3D8EA),
      outline: const Color(0xFF8E94B4),
      outlineVariant: white.withValues(alpha: 0.16),
    );

    // Everything text can sit on: the bare mesh, and a card (with its sheen)
    // over each mesh colour, plus the opaque surfaces of sheets and dialogs.
    final textSurfaces = <Color>[
      ..._surfacesOf(withSurfaces),
      for (final color in mesh) ...[
        color,
        Contrast.composite(highlight, Contrast.composite(card, color)),
        Contrast.composite(highlight, Contrast.composite(accentCard, color)),
      ],
    ];
    final scheme = _enforceContrast(withSurfaces, textSurfaces);

    return _Look(
      scheme: scheme,
      textSurfaces: textSurfaces,
      decor: NizamDecor(
        background: BackgroundKind.mesh,
        backgroundColors: mesh,
        patternColor: mesh.first,
        cardColor: card,
        cardBorder: white.withValues(alpha: 0.20),
        cardHighlight: highlight,
        accentCardColor: accentCard,
        onAccentCard: scheme.onSurface,
        barColor: white.withValues(alpha: 0.10),
        glow: scheme.primary.withValues(alpha: 0.12),
        blurSigma: reduceBlur ? 0 : 28,
        floatingNav: true,
        specular: white.withValues(alpha: 0.55),
      ),
    );
  }

  /// True black for AMOLED screens (black pixels are switched off, which
  /// saves battery) with a single neon accent.
  static _Look _midnight(Color seed) {
    const black = Color(0xFF000000);
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );
    final withSurfaces = base.copyWith(
      surface: black,
      surfaceContainerLowest: black,
      surfaceContainerLow: const Color(0xFF0B0B0B),
      surfaceContainer: const Color(0xFF111111),
      surfaceContainerHigh: const Color(0xFF171717),
      surfaceContainerHighest: const Color(0xFF1E1E1E),
      onSurface: const Color(0xFFF2F2F2),
      onSurfaceVariant: const Color(0xFFB8B8B8),
      outline: const Color(0xFF6E6E6E),
      outlineVariant: const Color(0xFF2A2A2A),
      // The accent is used at full strength rather than as Material's usual
      // pastel, which is what gives the neon look.
      primary: seed,
      primaryContainer: Contrast.composite(seed.withValues(alpha: 0.22), black),
      onPrimaryContainer: Color.lerp(seed, const Color(0xFFFFFFFF), 0.35),
      secondary: Color.lerp(seed, const Color(0xFFFFFFFF), 0.4),
      secondaryContainer: const Color(0xFF1E1E1E),
      onSecondaryContainer: const Color(0xFFF2F2F2),
      tertiary: Color.lerp(seed, const Color(0xFFFFFFFF), 0.2),
    );
    final surfaces = _surfacesOf(withSurfaces);
    final scheme = _enforceContrast(withSurfaces, surfaces);
    return _Look(
      scheme: scheme,
      textSurfaces: surfaces,
      decor: NizamDecor(
        background: BackgroundKind.solid,
        backgroundColors: const [black],
        patternColor: black,
        cardColor: scheme.surfaceContainerLow,
        cardBorder: scheme.primary.withValues(alpha: 0.30),
        cardHighlight: black.withValues(alpha: 0),
        accentCardColor: scheme.primaryContainer,
        onAccentCard: scheme.onPrimaryContainer,
        barColor: black,
        glow: scheme.primary.withValues(alpha: 0.14),
        blurSigma: 0,
      ),
    );
  }

  /// Warm beige with an Islamic geometric star pattern behind the content.
  static _Look _sand(Color seed) {
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );
    final withSurfaces = base.copyWith(
      surface: const Color(0xFFF4EADB),
      surfaceContainerLowest: const Color(0xFFFCF6EC),
      surfaceContainerLow: const Color(0xFFF8EFE2),
      surfaceContainer: const Color(0xFFF0E4D2),
      surfaceContainerHigh: const Color(0xFFEADCC7),
      surfaceContainerHighest: const Color(0xFFE3D3BB),
      onSurface: const Color(0xFF33281D),
      onSurfaceVariant: const Color(0xFF5E4E3D),
      outline: const Color(0xFF8F7B64),
      outlineVariant: const Color(0xFFD4C2A8),
    );
    final pattern = const Color(0xFF8A6A45).withValues(alpha: 0.13);
    final surfaces = <Color>[
      ..._surfacesOf(withSurfaces),
      // Text placed straight on the page can cross a pattern line.
      Contrast.composite(pattern, withSurfaces.surface),
    ];
    final scheme = _enforceContrast(withSurfaces, surfaces);
    return _Look(
      scheme: scheme,
      textSurfaces: surfaces,
      decor: NizamDecor(
        background: BackgroundKind.pattern,
        backgroundColors: [scheme.surface],
        patternColor: pattern,
        cardColor: scheme.surfaceContainerLowest,
        cardBorder: scheme.outlineVariant,
        cardHighlight: scheme.surface.withValues(alpha: 0),
        accentCardColor: scheme.secondaryContainer,
        onAccentCard: scheme.onSecondaryContainer,
        barColor: scheme.surfaceContainerLow,
        glow: const Color(0xFF8A6A45).withValues(alpha: 0.10),
        blurSigma: 0,
      ),
    );
  }

  /// Deep blue fading into teal.
  static _Look _ocean(Color seed) {
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );
    const top = Color(0xFF05182B);
    const bottom = Color(0xFF063238);
    final withSurfaces = base.copyWith(
      surface: const Color(0xFF061C2E),
      surfaceContainerLowest: top,
      surfaceContainerLow: const Color(0xFF0B2A3D),
      surfaceContainer: const Color(0xFF0E3246),
      surfaceContainerHigh: const Color(0xFF123B51),
      surfaceContainerHighest: const Color(0xFF17465E),
      onSurface: const Color(0xFFE8F6FA),
      onSurfaceVariant: const Color(0xFFB7D0DA),
      outline: const Color(0xFF6F93A3),
      outlineVariant: const Color(0xFF1F4F66),
    );
    final surfaces = <Color>[..._surfacesOf(withSurfaces), top, bottom];
    final scheme = _enforceContrast(withSurfaces, surfaces);
    return _Look(
      scheme: scheme,
      textSurfaces: surfaces,
      decor: NizamDecor(
        background: BackgroundKind.gradient,
        backgroundColors: const [top, bottom],
        patternColor: top,
        cardColor: scheme.surfaceContainerLow,
        cardBorder: scheme.outlineVariant,
        cardHighlight: top.withValues(alpha: 0),
        accentCardColor: scheme.secondaryContainer,
        onAccentCard: scheme.onSecondaryContainer,
        barColor: top,
        glow: top.withValues(alpha: 0),
        blurSigma: 0,
      ),
    );
  }

  /// Liquid Glass (light): milky white glass over soft pastel colour, dark
  /// text, bright rims of light.
  static _Look _glassLight(Color seed, bool reduceBlur) {
    const white = Color(0xFFFFFFFF);
    final base = ColorScheme.fromSeed(seedColor: seed);
    final mesh = <Color>[
      const Color(0xFFEEF1FF),
      const Color(0xFFFCF1F7),
      Color.lerp(base.primaryContainer, white, 0.25)!,
      Color.lerp(base.tertiaryContainer, white, 0.25)!,
      Color.lerp(base.secondaryContainer, const Color(0xFFFFD6E7), 0.5)!,
      Color.lerp(base.primaryContainer, const Color(0xFFC9F2FF), 0.55)!,
    ];
    final card = white.withValues(alpha: 0.55);
    final accentCard = white.withValues(alpha: 0.72);
    final highlight = white.withValues(alpha: 0.35);
    final withSurfaces = base.copyWith(
      surface: const Color(0xFFF6F7FC),
      surfaceContainerLowest: white,
      surfaceContainerLow: const Color(0xFFF1F3FA),
      surfaceContainer: const Color(0xFFEBEEF7),
      surfaceContainerHigh: const Color(0xFFE5E8F3),
      surfaceContainerHighest: const Color(0xFFDDE1EE),
      onSurface: const Color(0xFF161827),
      onSurfaceVariant: const Color(0xFF454A60),
      outline: const Color(0xFF7A7F96),
      outlineVariant: white.withValues(alpha: 0.75),
    );
    final textSurfaces = <Color>[
      ..._surfacesOf(withSurfaces),
      for (final color in mesh) ...[
        color,
        Contrast.composite(highlight, Contrast.composite(card, color)),
        Contrast.composite(accentCard, color),
      ],
    ];
    final scheme = _enforceContrast(withSurfaces, textSurfaces);
    return _Look(
      scheme: scheme,
      textSurfaces: textSurfaces,
      decor: NizamDecor(
        background: BackgroundKind.mesh,
        backgroundColors: mesh,
        patternColor: mesh.first,
        cardColor: card,
        cardBorder: white.withValues(alpha: 0.70),
        cardHighlight: highlight,
        accentCardColor: accentCard,
        onAccentCard: scheme.onSurface,
        barColor: white.withValues(alpha: 0.55),
        glow: const Color(0xFF5B6280).withValues(alpha: 0.12),
        blurSigma: reduceBlur ? 0 : 28,
        floatingNav: true,
        specular: white.withValues(alpha: 0.95),
      ),
    );
  }

  /// A painted theme: fixed surface tones (lightest to darkest container),
  /// an optional gradient behind the page, and the accent for everything
  /// else.
  static _Look _painted({
    required Color seed,
    required Brightness brightness,
    required List<int> levels,
    required int onSurface,
    required int onSurfaceVariant,
    required int outline,
    required int outlineVariant,
    required List<int> background,
    double glow = 0,
  }) {
    final base = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final withSurfaces = base.copyWith(
      surface: Color(levels[0]),
      surfaceContainerLowest: Color(levels[1]),
      surfaceContainerLow: Color(levels[2]),
      surfaceContainer: Color(levels[3]),
      surfaceContainerHigh: Color(levels[4]),
      surfaceContainerHighest: Color(levels[5]),
      onSurface: Color(onSurface),
      onSurfaceVariant: Color(onSurfaceVariant),
      outline: Color(outline),
      outlineVariant: Color(outlineVariant),
    );
    final backgroundColors = [for (final c in background) Color(c)];
    final surfaces = [..._surfacesOf(withSurfaces), ...backgroundColors];
    final scheme = _enforceContrast(withSurfaces, surfaces);
    return _Look(
      scheme: scheme,
      textSurfaces: surfaces,
      decor: NizamDecor(
        background: backgroundColors.length > 1
            ? BackgroundKind.gradient
            : BackgroundKind.solid,
        backgroundColors: backgroundColors,
        patternColor: backgroundColors.first,
        cardColor: scheme.surfaceContainerLow,
        cardBorder: scheme.outlineVariant,
        cardHighlight: backgroundColors.first.withValues(alpha: 0),
        accentCardColor: scheme.secondaryContainer,
        onAccentCard: scheme.onSecondaryContainer,
        barColor: scheme.surfaceContainerLow,
        glow: scheme.primary.withValues(alpha: glow),
        blurSigma: 0,
      ),
    );
  }

  /// Blush pink and warm white.
  static _Look _rose(Color seed) => _painted(
    seed: seed,
    brightness: Brightness.light,
    levels: const [
      0xFFFFF6F7, 0xFFFFFFFF, 0xFFFFF0F2, //
      0xFFFCE4E8, 0xFFF8D7DD, 0xFFF3CAD2,
    ],
    onSurface: 0xFF3A1F27,
    onSurfaceVariant: 0xFF6B4650,
    outline: 0xFFA07A84,
    outlineVariant: 0xFFEBCBD3,
    background: const [0xFFFFF6F7, 0xFFFDE8EE],
    glow: 0.08,
  );

  /// Soft lilac.
  static _Look _lavender(Color seed) => _painted(
    seed: seed,
    brightness: Brightness.light,
    levels: const [
      0xFFF6F3FF, 0xFFFFFFFF, 0xFFF0EBFF, //
      0xFFE8E1FB, 0xFFDFD6F6, 0xFFD6CCF0,
    ],
    onSurface: 0xFF2A2340,
    onSurfaceVariant: 0xFF5B5275,
    outline: 0xFF8C83A8,
    outlineVariant: 0xFFD9D1F0,
    background: const [0xFFF6F3FF, 0xFFEAE3FF],
    glow: 0.08,
  );

  /// Deep evergreen.
  static _Look _forest(Color seed) => _painted(
    seed: seed,
    brightness: Brightness.dark,
    levels: const [
      0xFF0D1A14, 0xFF08120E, 0xFF12231B, //
      0xFF172C22, 0xFF1C3529, 0xFF223F31,
    ],
    onSurface: 0xFFE7F3EC,
    onSurfaceVariant: 0xFFB5CEC0,
    outline: 0xFF6F907E,
    outlineVariant: 0xFF254535,
    background: const [0xFF0A1611, 0xFF10261C],
  );

  /// Warm coffee browns.
  static _Look _mocha(Color seed) => _painted(
    seed: seed,
    brightness: Brightness.dark,
    levels: const [
      0xFF1E1714, 0xFF16110F, 0xFF261E1A, //
      0xFF2D2420, 0xFF352B26, 0xFF3E332D,
    ],
    onSurface: 0xFFF3E9E2,
    onSurfaceVariant: 0xFFD0BFB3,
    outline: 0xFF9A867A,
    outlineVariant: 0xFF4A3D35,
    background: const [0xFF1B1512, 0xFF251C17],
  );

  /// Cool arctic slate.
  static _Look _nord(Color seed) => _painted(
    seed: seed,
    brightness: Brightness.dark,
    levels: const [
      0xFF2E3440, 0xFF272C36, 0xFF343B48, //
      0xFF3B4252, 0xFF434C5E, 0xFF4C566A,
    ],
    onSurface: 0xFFECEFF4,
    onSurfaceVariant: 0xFFD8DEE9,
    outline: 0xFF8C96A8,
    outlineVariant: 0xFF4C566A,
    background: const [0xFF2E3440],
  );

  /// Dusk: plum fading into ember.
  static _Look _sunset(Color seed) => _painted(
    seed: seed,
    brightness: Brightness.dark,
    levels: const [
      0xFF2A1230, 0xFF1F0C25, 0xFF33173A, //
      0xFF3B1C41, 0xFF45224A, 0xFF502A54,
    ],
    onSurface: 0xFFFBEFF3,
    onSurfaceVariant: 0xFFE2C7D3,
    outline: 0xFFA98599,
    outlineVariant: 0xFF5A3358,
    background: const [0xFF221030, 0xFF3A1626],
    glow: 0.14,
  );

  // ── Shared plumbing ───────────────────────────────────────────────────────

  static List<Color> _surfacesOf(ColorScheme scheme) => [
    scheme.surface,
    scheme.surfaceContainerLowest,
    scheme.surfaceContainerLow,
    scheme.surfaceContainer,
    scheme.surfaceContainerHigh,
    scheme.surfaceContainerHighest,
  ];

  /// Returns [scheme] with every text colour guaranteed to reach 4.5:1 on
  /// the backgrounds it is used on.
  ///
  /// Colours that already pass are left exactly as they were, so a well
  /// behaved accent is not altered at all.
  static ColorScheme _enforceContrast(
    ColorScheme scheme,
    List<Color> surfaces,
  ) {
    // Colours used as text or icons directly on the theme's surfaces.
    final primary = Contrast.ensure(scheme.primary, surfaces);
    final secondary = Contrast.ensure(scheme.secondary, surfaces);
    final error = Contrast.ensure(scheme.error, surfaces);

    // Labels on a primary fill (buttons, the life-score card). Keep the
    // generated colour when it passes, otherwise use black or white.
    final onPrimary = Contrast.ratio(scheme.onPrimary, primary) >= Contrast.text
        ? scheme.onPrimary
        : Contrast.onColor(primary);
    // The life-score card fades from primary to tertiary under that label.
    final tertiary = Contrast.ensure(scheme.tertiary, [onPrimary]);

    return scheme.copyWith(
      onSurface: Contrast.ensure(scheme.onSurface, surfaces),
      onSurfaceVariant: Contrast.ensure(scheme.onSurfaceVariant, surfaces),
      primary: primary,
      onPrimary: onPrimary,
      onPrimaryContainer: Contrast.ensure(scheme.onPrimaryContainer, [
        scheme.primaryContainer,
      ]),
      secondary: secondary,
      onSecondary: Contrast.ensure(scheme.onSecondary, [secondary]),
      onSecondaryContainer: Contrast.ensure(scheme.onSecondaryContainer, [
        scheme.secondaryContainer,
      ]),
      tertiary: tertiary,
      onTertiary: onPrimary,
      onTertiaryContainer: Contrast.ensure(scheme.onTertiaryContainer, [
        scheme.tertiaryContainer,
      ]),
      error: error,
      onError: Contrast.ensure(scheme.onError, [error]),
      onErrorContainer: Contrast.ensure(scheme.onErrorContainer, [
        scheme.errorContainer,
      ]),
      onInverseSurface: Contrast.ensure(scheme.onInverseSurface, [
        scheme.inverseSurface,
      ]),
    );
  }

  static ThemeData _assemble(_Look look, ThemeConfig config) {
    final scheme = look.scheme;
    final decor = look.decor.copyWith(cardRadius: config.cornerRadius);
    final radius = config.cornerRadius;
    final base = ThemeData(
      colorScheme: scheme,
      brightness: scheme.brightness,
      fontFamily: config.font.family,
    );
    final text = base.textTheme;
    // Themes with a painted background leave the page itself see-through;
    // `PageBackground` draws behind it.
    final pageColor = decor.background == BackgroundKind.solid
        ? scheme.surface
        : scheme.surface.withValues(alpha: 0);

    return base.copyWith(
      extensions: [NizamColors.on(look.textSurfaces), decor],
      scaffoldBackgroundColor: pageColor,
      appBarTheme: AppBarTheme(
        backgroundColor: pageColor,
        surfaceTintColor: pageColor,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: decor.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      // Smooth, consistent page transitions everywhere.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SmoothPageTransitionsBuilder(),
          TargetPlatform.iOS: SmoothPageTransitionsBuilder(),
          TargetPlatform.linux: SmoothPageTransitionsBuilder(),
          TargetPlatform.macOS: SmoothPageTransitionsBuilder(),
          TargetPlatform.windows: SmoothPageTransitionsBuilder(),
          TargetPlatform.fuchsia: SmoothPageTransitionsBuilder(),
        },
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: decor.barColor,
        surfaceTintColor: decor.barColor.withValues(alpha: 0),
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w500,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surface.withValues(alpha: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radius + 6),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: scheme.surfaceContainerHigh.withValues(alpha: 0),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}

/// One fully worked-out look: colours, decoration, and the list of
/// backgrounds its text has been checked against.
class _Look {
  const _Look({
    required this.scheme,
    required this.decor,
    required this.textSurfaces,
  });

  final ColorScheme scheme;
  final NizamDecor decor;
  final List<Color> textSurfaces;
}
