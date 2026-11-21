import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/nizam_theme.dart';

/// The rounded surface every block of content sits on.
///
/// It draws itself the way the current theme asks: a flat tonal card in the
/// classic themes, a neon-edged panel in Midnight, and Liquid Glass (frosted
/// blur with a bright rim of light along the edge) in the Glass themes.
/// Tappable cards sink slightly under the finger.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Uses the theme's accent card treatment (the daily quote card).
  final bool highlighted;

  /// The default radius; the theme's corner style overrides it.
  static const double radius = 22;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _pressed = false;

  void _press(bool down) {
    if (widget.onTap == null || _pressed == down) return;
    setState(() => _pressed = down);
  }

  @override
  Widget build(BuildContext context) {
    final decor = context.decor;
    final radius = decor.cardRadius;
    final borderRadius = BorderRadius.circular(radius);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: widget.highlighted ? decor.accentCardColor : decor.cardColor,
        border: decor.hasSpecular
            ? null
            : Border.all(color: decor.cardBorder),
      ),
      // A sheen across the top of the card; invisible outside Glass.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [
              decor.cardHighlight,
              decor.cardHighlight.withValues(alpha: 0),
            ],
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: borderRadius,
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );

    if (decor.hasSpecular) {
      // Liquid Glass: light catches the top-left rim and fades around the
      // card, brighter than the hairline border of the other themes.
      card = CustomPaint(
        foregroundPainter: _RimPainter(
          radius: radius,
          light: decor.specular,
          base: decor.cardBorder,
        ),
        child: card,
      );
    }

    if (decor.hasBlur) {
      // Frosted glass: blur whatever is behind the card. The filter joins
      // the page's shared backdrop (see PageBackground) to stay cheap.
      card = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter.grouped(
          filter: ImageFilter.blur(
            sigmaX: decor.blurSigma,
            sigmaY: decor.blurSigma,
          ),
          child: card,
        ),
      );
    }

    // The glow is skipped when the theme has none (most of them), which
    // saves a blurred shadow per card.
    if (decor.glow.a > 0) {
      card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(color: decor.glow, blurRadius: 18, spreadRadius: -4),
          ],
        ),
        child: card,
      );
    }

    // Only tappable cards need the press animation.
    if (widget.onTap == null) return card;
    return Listener(
      onPointerDown: (_) => _press(true),
      onPointerUp: (_) => _press(false),
      onPointerCancel: (_) => _press(false),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? 0.975 : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: card,
      ),
    );
  }
}

/// The bright rim of a Liquid Glass card.
class _RimPainter extends CustomPainter {
  _RimPainter({required this.radius, required this.light, required this.base});

  final double radius;
  final Color light;
  final Color base;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.6),
      Radius.circular(radius),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, base, base.withValues(alpha: base.a * 0.5), light.withValues(alpha: light.a * 0.6)],
          stops: const [0, 0.35, 0.7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.radius != radius || old.light != light || old.base != base;
}

/// A card title with an optional action on the opposite side.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
