/// The looks the user can pick in Settings.
enum AppThemeStyle {
  /// Classic Light or Classic Dark, following the phone's setting.
  system,
  classicLight,
  classicDark,

  /// Glassmorphism: frosted cards over a soft gradient mesh.
  glass,

  /// True black for AMOLED screens, with one neon accent.
  midnight,

  /// Warm beige with an Islamic geometric pattern.
  sand,

  /// Deep blue and teal.
  ocean,

  // Added later. New styles always go at the end, because the saved
  // setting is the style's name.

  /// Liquid Glass, light: frosted white glass over soft pastel colour.
  glassLight,

  /// Blush pink and warm white.
  rose,

  /// Soft lilac.
  lavender,

  /// Deep evergreen.
  forest,

  /// Warm coffee browns.
  mocha,

  /// Cool arctic slate.
  nord,

  /// Dusk: plum fading into ember.
  sunset,
}

/// How round cards and sheets are.
enum CornerStyle {
  sharp(12),
  rounded(22),
  round(30);

  const CornerStyle(this.radius);

  final double radius;

  static CornerStyle fromRadius(int radius) => values.firstWhere(
    (c) => c.radius == radius,
    orElse: () => CornerStyle.rounded,
  );
}

/// Bundled typefaces. All three cover Arabic and Latin and ship inside the
/// app, so they work offline.
enum AppFont {
  cairo('Cairo'),
  tajawal('Tajawal'),
  plex('IBM Plex Sans Arabic');

  const AppFont(this.family);

  /// Family name as declared in pubspec.yaml.
  final String family;
}

/// Accent colours offered in the picker (ARGB).
const List<int> accentChoices = [
  0xFF0E8A6E, // emerald
  0xFF00ACC1, // cyan
  0xFF1E88E5, // blue
  0xFF5C6BC0, // indigo
  0xFF8E24AA, // purple
  0xFFD81B60, // pink
  0xFFE53935, // red
  0xFFFB8C00, // orange
  0xFFFFB300, // amber
  0xFF7CB342, // lime
];

/// Everything that determines how the app looks.
class ThemeConfig {
  const ThemeConfig({
    this.style = AppThemeStyle.system,
    this.accent,
    this.font = AppFont.cairo,
    this.reduceBlur = false,
    this.cornerRadius = 22,
  });

  final AppThemeStyle style;

  /// ARGB accent chosen by the user (or read from the wallpaper), or `null`
  /// to use the theme's own accent.
  final int? accent;

  final AppFont font;

  /// Turns off the live blur of the Glass themes for slower phones.
  final bool reduceBlur;

  /// Corner radius of cards (see [CornerStyle]).
  final double cornerRadius;

  @override
  bool operator ==(Object other) =>
      other is ThemeConfig &&
      other.style == style &&
      other.accent == accent &&
      other.font == font &&
      other.reduceBlur == reduceBlur &&
      other.cornerRadius == cornerRadius;

  @override
  int get hashCode =>
      Object.hash(style, accent, font, reduceBlur, cornerRadius);
}
