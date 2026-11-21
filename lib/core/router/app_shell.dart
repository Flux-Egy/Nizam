import 'dart:ui' show ImageFilter;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/nizam_theme.dart';

/// The frame around the main screens: the current tab plus the bottom
/// navigation bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  /// Provided by go_router; keeps each tab's state alive while switching.
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final decor = context.decor;
    final bar = NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          // Tapping the current tab again returns to its first screen.
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.checklist_rounded),
            selectedIcon: const Icon(Icons.checklist_rtl_rounded),
            label: l10n.navTasks,
          ),
          NavigationDestination(
            icon: const Icon(Icons.track_changes_outlined),
            selectedIcon: const Icon(Icons.track_changes_rounded),
            label: l10n.navHabits,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded),
            label: l10n.navHealth,
          ),
          NavigationDestination(
            icon: const Icon(Icons.mosque_outlined),
            selectedIcon: const Icon(Icons.mosque_rounded),
            label: l10n.navDeen,
          ),
        ],
      );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: decor.floatingNav ? _FloatingBar(child: bar) : bar,
    );
  }
}

/// Liquid Glass: the tab bar floats above the page as a frosted pill with
/// a bright rim, instead of being docked to the bottom edge.
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.child});

  final NavigationBar child;

  @override
  Widget build(BuildContext context) {
    final decor = context.decor;
    const radius = BorderRadius.all(Radius.circular(34));
    Widget pill = DecoratedBox(
      decoration: BoxDecoration(
        color: decor.barColor,
        borderRadius: radius,
        border: Border.all(color: decor.specular.withValues(alpha: 0.5)),
      ),
      child: NavigationBarTheme(
        data: NavigationBarTheme.of(context).copyWith(
          backgroundColor: decor.barColor.withValues(alpha: 0),
          height: 66,
          // The pill is narrower than the screen: slightly smaller labels
          // keep long ones like "الإعدادات" clear of its rounded ends.
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final base = NavigationBarTheme.of(
              context,
            ).labelTextStyle?.resolve(states);
            return base?.copyWith(fontSize: 11);
          }),
        ),
        child: child,
      ),
    );
    if (decor.hasBlur) {
      pill = BackdropFilter.grouped(
        filter: ImageFilter.blur(
          sigmaX: decor.blurSigma,
          sigmaY: decor.blurSigma,
        ),
        child: pill,
      );
    }
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: decor.glow,
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(borderRadius: radius, child: pill),
      ),
    );
  }
}
