import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/adhkar/domain/dhikr.dart';
import '../../features/adhkar/presentation/adhkar_screen.dart';
import '../../features/deen/presentation/deen_screen.dart';
import '../../features/habits/presentation/habit_detail_screen.dart';
import '../../features/habits/presentation/habits_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/prayer/presentation/prayer_settings_screen.dart';
import '../../features/prayer/presentation/qibla_screen.dart';
import '../../features/quran/presentation/quran_screen.dart';
import '../../features/settings/presentation/appearance_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../providers.dart';
import '../theme/page_background.dart';
import 'app_shell.dart';

/// Paths of the main tabs. Notification payloads use these too.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String tasks = '/tasks';
  static const String habits = '/habits';
  static const String deen = '/deen';
  static const String prayerSettings = '/deen/prayer-settings';
  static const String quran = '/deen/quran';
  static const String qibla = '/deen/qibla';
  static String adhkar(AdhkarCategory category) =>
      '/deen/adhkar/${category.name}';
  static const String settings = '/settings';
  static const String appearance = '/settings/appearance';
}

/// The app's navigation: five tabs inside a shell with a bottom bar, plus
/// full-screen detail pages on top of it.
final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    // If a notification launched the app, start on the screen it points to.
    initialLocation: ref.watch(launchRouteProvider) ?? AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            PageBackground(child: AppShell(navigationShell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                builder: (context, state) => const TasksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.habits,
                builder: (context, state) => const HabitsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    // Cover the bottom bar while a habit is open.
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => PageBackground(
                      child: HabitDetailScreen(
                        habitId: state.pathParameters['id']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.deen,
                builder: (context, state) => const DeenScreen(),
                routes: [
                  GoRoute(
                    path: 'prayer-settings',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: PrayerSettingsScreen()),
                  ),
                  GoRoute(
                    path: 'qibla',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: QiblaScreen()),
                  ),
                  GoRoute(
                    path: 'quran',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: QuranScreen()),
                  ),
                  GoRoute(
                    path: 'adhkar/:category',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) {
                      final name = state.pathParameters['category'];
                      final category = AdhkarCategory.values.firstWhere(
                        (c) => c.name == name,
                        orElse: () => AdhkarCategory.morning,
                      );
                      return PageBackground(
                        child: AdhkarScreen(category: category),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'appearance',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: AppearanceScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
