import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'nizam_theme.dart';

/// Paints the current theme's background behind a whole page.
///
/// Wrap every top-level route in one of these (the router does it). Screens
/// then use an ordinary [Scaffold]; in themes with a painted background the
/// scaffold itself is transparent, so this shows through.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final decor = context.decor;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Cross-fade when the kind of background changes (e.g. Sand → Glass).
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          child: RepaintBoundary(
            // The background is static, so it is rasterised once and reused
            // while the content above it scrolls.
            key: ValueKey(decor.background),
            child: CustomPaint(
              painter: _BackgroundPainter(
                decor.background,
                decor.backgroundColors,
                decor.patternColor,
              ),
              size: Size.infinite,
            ),
          ),
        ),
        // One shared backdrop for every frosted card on the page. Without
        // it each card would snapshot and blur the screen separately, which
        // is what makes glass UIs stutter on cheaper phones.
        BackdropGroup(child: child),
      ],
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.kind, this.colors, this.patternColor);

  final BackgroundKind kind;
  final List<Color> colors;
  final Color patternColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    switch (kind) {
      case BackgroundKind.solid:
        canvas.drawRect(rect, Paint()..color = colors.first);
      case BackgroundKind.gradient:
        _paintGradient(canvas, rect, colors.first, colors.last);
      case BackgroundKind.mesh:
        _paintMesh(canvas, rect);
      case BackgroundKind.pattern:
        canvas.drawRect(rect, Paint()..color = colors.first);
        _paintStars(canvas, size);
    }
  }

  void _paintGradient(Canvas canvas, Rect rect, Color top, Color bottom) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
  }

  /// A dark gradient with large soft blobs of colour: the "mesh" that the
  /// frosted cards of the Glass theme float over.
  void _paintMesh(Canvas canvas, Rect rect) {
    _paintGradient(canvas, rect, colors[0], colors[1]);
    final blobs = colors.skip(2).toList();
    // Position (as a fraction of the page) and radius (as a fraction of the
    // page width) of each blob.
    const layout = [
      (Offset(0.12, 0.10), 0.75),
      (Offset(0.95, 0.34), 0.70),
      (Offset(0.05, 0.66), 0.65),
      (Offset(0.85, 0.92), 0.80),
    ];
    for (var i = 0; i < blobs.length && i < layout.length; i++) {
      final (position, relativeRadius) = layout[i];
      final center = Offset(
        rect.width * position.dx,
        rect.height * position.dy,
      );
      final radius = rect.width * relativeRadius;
      final color = blobs[i];
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0.25, 1],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  /// A tiling of eight-pointed stars (two overlapping squares), the motif
  /// found throughout Islamic geometric art.
  void _paintStars(Canvas canvas, Size size) {
    const tile = 64.0;
    final paint = Paint()
      ..color = patternColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final star = Path();
    const radius = tile * 0.36;
    for (final turn in [0.0, math.pi / 4]) {
      for (var corner = 0; corner < 4; corner++) {
        final angle = turn + corner * math.pi / 2;
        final point = Offset(math.cos(angle), math.sin(angle)) * radius;
        corner == 0
            ? star.moveTo(point.dx, point.dy)
            : star.lineTo(point.dx, point.dy);
      }
      star.close();
    }

    for (var y = 0.0; y < size.height + tile; y += tile) {
      for (var x = 0.0; x < size.width + tile; x += tile) {
        canvas.drawPath(star.shift(Offset(x, y)), paint);
        // A small diamond where four stars meet ties the pattern together.
        final middle = Offset(x + tile / 2, y + tile / 2);
        const reach = tile * 0.14;
        canvas.drawPath(
          Path()
            ..moveTo(middle.dx, middle.dy - reach)
            ..lineTo(middle.dx + reach, middle.dy)
            ..lineTo(middle.dx, middle.dy + reach)
            ..lineTo(middle.dx - reach, middle.dy)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) =>
      old.kind != kind ||
      old.patternColor != patternColor ||
      !_sameColors(old.colors, colors);

  static bool _sameColors(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
