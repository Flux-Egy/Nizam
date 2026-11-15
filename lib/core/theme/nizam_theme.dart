import 'package:material_ui/material_ui.dart';

import 'contrast.dart';

/// Semantic colours that Material's [ColorScheme] has no slot for.
///
/// Widgets never use literal colours. They ask the theme: "the colour for
/// high priority", "the streak flame colour". Each theme supplies versions
/// that are tuned to stay readable (at least 4.5:1) on its own surfaces.
@immutable
class NizamColors extends ThemeExtension<NizamColors> {
  const NizamColors({
    required this.red,
    required this.orange,
    required this.amber,
    required this.green,
    required this.blue,
    required this.purple,
    required this.brown,
    required this.slate,
    required this.surfaces,
  });

  /// Builds the palette for a theme whose text sits on [surfaces].
  factory NizamColors.on(List<Color> surfaces) {
    Color tuned(int argb) => Contrast.ensure(Color(argb), surfaces);
    return NizamColors(
      red: tuned(0xFFE53935),
      orange: tuned(0xFFFB8C00),
      amber: tuned(0xFFFFB300),
      green: tuned(0xFF2E9E6B),
      blue: tuned(0xFF1E88E5),
      purple: tuned(0xFF8E24AA),
      brown: tuned(0xFF8D6E63),
      slate: tuned(0xFF78909C),
      surfaces: surfaces,
    );
  }

  final Color red;
  final Color orange;
  final Color amber;
  final Color green;
  final Color blue;
  final Color purple;
  final Color brown;
  final Color slate;

  /// The backgrounds text can end up on in this theme. Used by [readable].
  final List<Color> surfaces;

  /// Success / "done" / "clean".
  Color get success => green;

  /// The streak flame.
  Color get streak => orange;

  /// Trophies and best scores.
  Color get gold => amber;

  /// Makes a user-chosen colour (for example a habit's colour) safe to use
  /// for text and icons in this theme.
  Color readable(Color color) => Contrast.ensure(color, surfaces);

  /// The colour for a check mark or label placed on top of a solid [fill].
  Color onFill(Color fill) => Contrast.onColor(fill);

  @override
  NizamColors copyWith() => this;

  @override
  NizamColors lerp(NizamColors? other, double t) {
    if (other == null) return this;
    return NizamColors(
      red: Color.lerp(red, other.red, t)!,
      orange: Color.lerp(orange, other.orange, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      green: Color.lerp(green, other.green, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      purple: Color.lerp(purple, other.purple, t)!,
      brown: Color.lerp(brown, other.brown, t)!,
      slate: Color.lerp(slate, other.slate, t)!,
      surfaces: t < 0.5 ? surfaces : other.surfaces,
    );
  }
}

/// What is painted behind every screen.
enum BackgroundKind {
  /// One flat colour.
  solid,

  /// A top-to-bottom gradient.
  gradient,

  /// Soft glowing blobs over a dark gradient (Glass).
  mesh,

  /// An Islamic geometric star pattern (Sand).
  pattern,
}

/// The non-colour-scheme parts of a theme: page background, card surface
/// treatment, blur and glow.
@immutable
class NizamDecor extends ThemeExtension<NizamDecor> {
  const NizamDecor({
    required this.background,
    required this.backgroundColors,
    required this.patternColor,
    required this.cardColor,
    required this.cardBorder,
    required this.cardHighlight,
    required this.accentCardColor,
    required this.onAccentCard,
    required this.barColor,
    required this.glow,
    required this.blurSigma,
    this.cardRadius = 22,
    this.floatingNav = false,
    this.specular = const Color(0x00FFFFFF),
  });

  final BackgroundKind background;

  /// Base colour(s) of the page background. For [BackgroundKind.mesh] the
  /// first two are the gradient and the rest are the blobs.
  final List<Color> backgroundColors;

  /// Line colour of the geometric pattern.
  final Color patternColor;

  /// Fill of an ordinary card (translucent in Glass).
  final Color cardColor;
  final Color cardBorder;

  /// A faint sheen across the top of a card; transparent when unused.
  final Color cardHighlight;

  /// Fill and text colour of a highlighted card (the daily quote).
  final Color accentCardColor;
  final Color onAccentCard;

  /// Fill of the navigation bar and other bars docked to a screen edge.
  final Color barColor;

  /// Shadow colour under cards; transparent for flat themes.
  final Color glow;

  /// Strength of the frosted-glass blur behind cards. Zero means no blur
  /// (every theme except Glass, and Glass with "reduce blur" on).
  final double blurSigma;

  /// Corner radius of cards, from the user's corner style.
  final double cardRadius;

  /// The tab bar floats above the page as a frosted pill (Liquid Glass).
  final bool floatingNav;

  /// The bright rim light along a glass card's edge; transparent when the
  /// theme has none.
  final Color specular;

  bool get hasBlur => blurSigma > 0;
  bool get hasSpecular => specular.a > 0;

  @override
  NizamDecor copyWith({double? cardRadius}) => NizamDecor(
    background: background,
    backgroundColors: backgroundColors,
    patternColor: patternColor,
    cardColor: cardColor,
    cardBorder: cardBorder,
    cardHighlight: cardHighlight,
    accentCardColor: accentCardColor,
    onAccentCard: onAccentCard,
    barColor: barColor,
    glow: glow,
    blurSigma: blurSigma,
    cardRadius: cardRadius ?? this.cardRadius,
    floatingNav: floatingNav,
    specular: specular,
  );

  @override
  NizamDecor lerp(NizamDecor? other, double t) {
    if (other == null) return this;
    final later = t < 0.5 ? this : other;
    return NizamDecor(
      background: later.background,
      backgroundColors: later.backgroundColors,
      patternColor: Color.lerp(patternColor, other.patternColor, t)!,
      cardColor: Color.lerp(cardColor, other.cardColor, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardHighlight: Color.lerp(cardHighlight, other.cardHighlight, t)!,
      accentCardColor: Color.lerp(accentCardColor, other.accentCardColor, t)!,
      onAccentCard: Color.lerp(onAccentCard, other.onAccentCard, t)!,
      barColor: Color.lerp(barColor, other.barColor, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      blurSigma: later.blurSigma,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      floatingNav: later.floatingNav,
      specular: Color.lerp(specular, other.specular, t)!,
    );
  }
}

/// Shorthand: `context.colors.red`, `context.decor.cardColor`.
extension NizamThemeContext on BuildContext {
  NizamColors get colors => Theme.of(this).extension<NizamColors>()!;
  NizamDecor get decor => Theme.of(this).extension<NizamDecor>()!;
}
