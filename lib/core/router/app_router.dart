import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/adhkar/domain/dhikr.dart';
import '../../features/adhkar/presentation/adhkar_screen.dart';
import '../../features/deen/presentation/deen_screen.dart';
import '../../features/deen/presentation/hijri_screen.dart';
import '../../features/deen/presentation/ramadan_screen.dart';
import '../../features/deen/presentation/zakat_screen.dart';
import '../../features/health/presentation/wind_down_screen.dart';
import '../../features/habits/presentation/habit_detail_screen.dart';
import '../../features/habits/presentation/habits_screen.dart';
import '../../features/growth/presentation/achievements_screen.dart';
import '../../features/growth/presentation/monthly_report_screen.dart';
import '../../features/stats/presentation/weekly_review_screen.dart';
import '../../features/growth/presentation/thirty_day_screen.dart';
import '../../features/gym/presentation/exercise_library_screen.dart';
import '../../features/gym/presentation/gym_screen.dart';
import '../../features/gym/presentation/workout_editor_screen.dart';
import '../../features/diary/presentation/diary_screen.dart';
import '../../features/health/presentation/body_screen.dart';
import '../../features/health/presentation/health_screen.dart';
import '../../features/health/presentation/steps_screen.dart';
import '../../features/health/presentation/nutrition_screen.dart';
import '../../features/health/presentation/sleep_mood_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/search_screen.dart';
import '../../features/money/presentation/money_screen.dart';
import '../../features/recovery/presentation/recovery_friction_screen.dart';
import '../../features/recovery/presentation/recovery_history_screen.dart';
import '../../features/recovery/presentation/recovery_screen.dart';
import '../../features/recovery/presentation/urge_screen.dart';
import '../../features/planner/presentation/planner_screen.dart';
import '../../features/settings/presentation/about_screen.dart';
import '../../features/settings/presentation/goals_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/study/presentation/flashcards_screen.dart';
import '../../features/study/presentation/focus_screen.dart';
import '../../features/study/presentation/notes_screen.dart';
import '../../features/life/presentation/books_screen.dart';
import '../../features/life/presentation/ideas_screen.dart';
import '../../features/life/presentation/life_screen.dart';
import '../../features/life/presentation/meal_planner_screen.dart';
import '../../features/life/presentation/yearly_goals_screen.dart';
import '../../features/study/presentation/timetable_screen.dart';
import '../../features/study/presentation/study_screen.dart';
import '../../features/onboarding/onboarding.dart';
import '../../features/tasbeeh/presentation/tasbeeh_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/prayer/presentation/prayer_settings_screen.dart';
import '../../features/quran/presentation/mushaf/mushaf_index_screen.dart';
import '../../features/quran/presentation/mushaf/mushaf_reader_screen.dart';
import '../../features/prayer/presentation/qibla_screen.dart';
import '../../features/quran/presentation/quran_screen.dart';
import '../../features/settings/presentation/appearance_screen.dart';
import '../../features/settings/presentation/finance_settings_screen.dart';
import '../../features/settings/presentation/sections_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../providers.dart';
import '../theme/page_background.dart';
import 'app_shell.dart';

/// Paths of the main tabs. Notification payloads use these too.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String welcome = '/welcome';
  static const String planner = '/home/planner';
  static const String study = '/home/study';
  static const String focus = '/home/study/focus';
  static const String flashcards = '/home/study/flashcards';
  static const String timetable = '/home/study/timetable';
  static const String notes = '/home/study/notes';
  static const String life = '/home/life';
  static const String books = '/home/life/books';
  static const String ideas = '/home/life/ideas';
  static const String mealPlanner = '/home/life/meals';
  static const String yearlyGoals = '/home/life/goals';
  static const String gym = '/home/gym';
  static String workout(String id) => '/home/gym/$id';
  static const String exerciseLibrary = '/home/gym/library';
  static const String body = '/home/body';
  static const String diary = '/home/diary';
  static const String nutrition = '/home/nutrition';
  static const String sleep = '/home/sleep';
  static const String stats = '/home/stats';
  static const String achievements = '/home/achievements';
  static const String report = '/home/report';
  static const String weeklyReview = '/home/week';
  static const String search = '/home/search';
  static const String thirtyDay = '/home/challenges';
  static const String money = '/home/money';
  static const String recovery = '/home/recovery';
  static const String recoveryUrge = '/home/recovery/urge';
  static const String recoveryHistory = '/home/recovery/history';
  static const String recoveryFriction = '/home/recovery/friction';
  static const String goals = '/settings/goals';
  static const String about = '/settings/about';
  static const String tasks = '/tasks';
  static const String habits = '/habits';
  static const String deen = '/deen';
  static const String prayerSettings = '/deen/prayer-settings';
  static const String quran = '/deen/quran';
  static const String qibla = '/deen/qibla';
  static const String mushaf = '/deen/mushaf';
  static const String hijri = '/deen/hijri';
  static const String tasbeeh = '/deen/tasbeeh';
  static String mushafPage(int page) => '/deen/mushaf/$page';
  static String adhkar(AdhkarCategory category) =>
      '/deen/adhkar/${category.name}';
  static const String settings = '/settings';
  static const String health = '/health';
  static const String steps = '/health/steps';
  static const String windDown = '/health/winddown';
  static const String ramadan = '/deen/ramadan';
  static const String zakat = '/deen/zakat';
  static const String appearance = '/settings/appearance';
  static const String financeSettings = '/settings/finance';
  static const String sections = '/settings/sections';
}

/// The app's navigation: five tabs (Home, Tasks, Habits, Health, Worship) inside a shell with a bottom bar, plus
/// full-screen detail pages on top of it.
final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootKey,
    // If a notification launched the app, start on the screen it points to.
    initialLocation: ref.watch(launchRouteProvider) ?? AppRoutes.home,
    // A new user first goes through the short setup.
    redirect: (context, state) {
      final done = ref.read(onboardingDoneProvider);
      final atWelcome = state.matchedLocation == AppRoutes.welcome;
      if (!done && !atWelcome) return AppRoutes.welcome;
      if (done && atWelcome) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) =>
            const PageBackground(child: OnboardingScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            PageBackground(child: AppShell(navigationShell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  _page(rootKey, 'planner', (_) => const PlannerScreen()),
                  GoRoute(
                    path: 'life',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: LifeScreen()),
                    routes: [
                      _page(rootKey, 'books', (_) => const BooksScreen()),
                      _page(rootKey, 'ideas', (_) => const IdeasScreen()),
                      _page(rootKey, 'meals', (_) => const MealPlannerScreen()),
                      _page(rootKey, 'goals', (_) => const YearlyGoalsScreen()),
                    ],
                  ),
                  GoRoute(
                    path: 'study',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: StudyScreen()),
                    routes: [
                      _page(rootKey, 'focus', (_) => const FocusScreen()),
                      _page(
                        rootKey,
                        'flashcards',
                        (_) => const FlashcardsScreen(),
                      ),
                      _page(
                        rootKey,
                        'timetable',
                        (_) => const TimetableScreen(),
                      ),
                      _page(rootKey, 'notes', (_) => const NotesScreen()),
                    ],
                  ),
                  GoRoute(
                    path: 'gym',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: GymScreen()),
                    routes: [
                      // Before ':id', so "library" is not read as an id.
                      _page(
                        rootKey,
                        'library',
                        (_) => const ExerciseLibraryScreen(),
                      ),
                      _page(
                        rootKey,
                        ':id',
                        (state) => WorkoutEditorScreen(
                          workoutId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                  _page(rootKey, 'nutrition', (_) => const NutritionScreen()),
                  _page(rootKey, 'sleep', (_) => const SleepMoodScreen()),
                  _page(rootKey, 'body', (_) => const BodyScreen()),
                  _page(rootKey, 'diary', (_) => const DiaryScreen()),
                  _page(rootKey, 'stats', (_) => const StatsScreen()),
                  _page(
                    rootKey,
                    'achievements',
                    (_) => const AchievementsScreen(),
                  ),
                  _page(rootKey, 'report', (_) => const MonthlyReportScreen()),
                  _page(rootKey, 'week', (_) => const WeeklyReviewScreen()),
                  _page(rootKey, 'search', (_) => const SearchScreen()),
                  _page(rootKey, 'challenges', (_) => const ThirtyDayScreen()),
                  _page(rootKey, 'money', (_) => const MoneyScreen()),
                  GoRoute(
                    path: 'recovery',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: RecoveryScreen()),
                    routes: [
                      _page(rootKey, 'urge', (_) => const UrgeScreen()),
                      _page(
                        rootKey,
                        'history',
                        (_) => const RecoveryHistoryScreen(),
                      ),
                      _page(
                        rootKey,
                        'friction',
                        (_) => const RecoveryFrictionScreen(),
                      ),
                    ],
                  ),
                ],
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
                path: AppRoutes.health,
                builder: (context, state) => const HealthScreen(),
                routes: [
                  _page(rootKey, 'steps', (_) => const StepsScreen()),
                  _page(rootKey, 'winddown', (_) => const WindDownScreen()),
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
                  _page(rootKey, 'ramadan', (_) => const RamadanScreen()),
                  _page(rootKey, 'zakat', (_) => const ZakatScreen()),
                  GoRoute(
                    path: 'hijri',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: HijriScreen()),
                  ),
                  GoRoute(
                    path: 'tasbeeh',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: TasbeehScreen()),
                  ),
                  GoRoute(
                    path: 'prayer-settings',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: PrayerSettingsScreen()),
                  ),
                  GoRoute(
                    path: 'mushaf',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) =>
                        const PageBackground(child: MushafIndexScreen()),
                    routes: [
                      _page(
                        rootKey,
                        ':page',
                        (state) => MushafReaderScreen(
                          initialPage:
                              int.tryParse(state.pathParameters['page']!) ?? 1,
                        ),
                      ),
                    ],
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
        ],
      ),
      // Settings: a full page opened from the gear on Home (its tab went to
      // Health).
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) =>
            const PageBackground(child: SettingsScreen()),
        routes: [
          _page(rootKey, 'goals', (_) => const GoalsScreen()),
          _page(rootKey, 'about', (_) => const AboutScreen()),
          _page(rootKey, 'appearance', (_) => const AppearanceScreen()),
          _page(rootKey, 'finance', (_) => const FinanceSettingsScreen()),
          _page(rootKey, 'sections', (_) => const SectionsScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// A full-screen page that covers the bottom bar.
GoRoute _page(
  GlobalKey<NavigatorState> rootKey,
  String path,
  Widget Function(GoRouterState state) build,
) => GoRoute(
  path: path,
  parentNavigatorKey: rootKey,
  builder: (context, state) => PageBackground(child: build(state)),
);
