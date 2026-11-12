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
  });

  final AppThemeStyle style;

  /// ARGB accent chosen by the user (or read from the wallpaper), or `null`
  /// to use the theme's own accent.
  final int? accent;

  final AppFont font;

  /// Turns off the live blur of the Glass theme for slower phones.
  final bool reduceBlur;

  @override
  bool operator ==(Object other) =>
      other is ThemeConfig &&
      other.style == style &&
      other.accent == accent &&
      other.font == font &&
      other.reduceBlur == reduceBlur;

  @override
  int get hashCode => Object.hash(style, accent, font, reduceBlur);
}
