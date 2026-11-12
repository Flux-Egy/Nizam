import 'dart:math' as math;
import 'dart:ui';

/// Colour-contrast maths (WCAG 2.x) used to keep every theme readable.
///
/// The accessibility guideline the app follows is a contrast ratio of at
/// least 4.5:1 between text and whatever is behind it.
abstract final class Contrast {
  /// Minimum ratio for normal-size text.
  static const double text = 4.5;

  /// Relative luminance of an opaque colour, 0 (black) to 1 (white).
  static double luminance(Color color) {
    double channel(double value) => value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(color.r) +
        0.7152 * channel(color.g) +
        0.0722 * channel(color.b);
  }

  /// Contrast ratio between two opaque colours, from 1 (same) to 21.
  static double ratio(Color a, Color b) {
    final la = luminance(a), lb = luminance(b);
    final lighter = math.max(la, lb), darker = math.min(la, lb);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// What you actually see when the translucent [foreground] is painted on
  /// top of the opaque [background].
  static Color composite(Color foreground, Color background) =>
      Color.alphaBlend(foreground, background.withValues(alpha: 1));

  /// Returns [foreground], nudged lighter or darker only as far as needed to
  /// reach [min] contrast against every colour in [backgrounds].
  ///
  /// The hue is kept, so a red stays recognisably red; it just becomes a
  /// lighter red on dark themes and a darker red on light ones.
  static Color ensure(
    Color foreground,
    Iterable<Color> backgrounds, {
    double min = text,
  }) {
    final against = backgrounds.toList();
    bool passes(Color c) => against.every((bg) => ratio(c, bg) >= min);
    final opaque = foreground.withValues(alpha: 1);
    if (against.isEmpty || passes(opaque)) return opaque;

    // Move away from the backgrounds: lighten on dark, darken on light.
    final average =
        against.map(luminance).reduce((a, b) => a + b) / against.length;
    final target = average < 0.18
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000);
    for (var step = 1; step <= 40; step++) {
      final candidate = Color.lerp(opaque, target, step / 40)!;
      if (passes(candidate)) return candidate;
    }
    // Mixed light and dark backgrounds can make one direction impossible;
    // fall back to whichever extreme does best.
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    double worst(Color c) => against.map((bg) => ratio(c, bg)).reduce(math.min);
    return worst(white) >= worst(black) ? white : black;
  }

  /// Black or white, whichever reads better on top of [fill].
  ///
  /// One of the two always reaches at least 4.58:1, because their contrast
  /// ratios against any colour multiply to 21.
  static Color onColor(Color fill) {
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    return ratio(white, fill) >= ratio(black, fill) ? white : black;
  }

  /// Darkens [color] until its luminance is at most [max]. Used to keep the
  /// decorative Glass background dark enough for light text on top of it.
  static Color capLuminance(Color color, double max) {
    var result = color.withValues(alpha: 1);
    const black = Color(0xFF000000);
    for (var step = 1; step <= 40 && luminance(result) > max; step++) {
      result = Color.lerp(color.withValues(alpha: 1), black, step / 40)!;
    }
    return result;
  }
}
