import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/nizam_theme.dart';

/// The rounded surface every block of content sits on.
///
/// It draws itself the way the current theme asks: a flat tonal card in the
/// classic themes, a neon-edged panel in Midnight, frosted glass in Glass.
class AppCard extends StatelessWidget {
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

  static const double radius = 22;

  @override
  Widget build(BuildContext context) {
    final decor = context.decor;
    final borderRadius = BorderRadius.circular(radius);

    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: highlighted ? decor.accentCardColor : decor.cardColor,
        border: Border.all(color: decor.cardBorder),
      ),
      // A faint sheen across the top edge; invisible outside Glass.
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
            onTap: onTap,
            borderRadius: borderRadius,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );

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

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(color: decor.glow, blurRadius: 18, spreadRadius: -4),
        ],
      ),
      child: card,
    );
  }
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
