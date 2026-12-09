// A fresh install: no data at all. Every screen has to open anyway, and say
// what it is waiting for instead of breaking.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nizam/core/router/app_router.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';

import 'support/test_app.dart';

/// Every route a person can reach without first creating something.
const _routes = <String>[
  AppRoutes.planner,
  AppRoutes.study,
  AppRoutes.flashcards,
  AppRoutes.timetable,
  AppRoutes.notes,
  AppRoutes.life,
  AppRoutes.books,
  AppRoutes.ideas,
  AppRoutes.mealPlanner,
  AppRoutes.yearlyGoals,
  AppRoutes.gym,
  AppRoutes.exerciseLibrary,
  AppRoutes.body,
  AppRoutes.diary,
  AppRoutes.nutrition,
  AppRoutes.sleep,
  AppRoutes.stats,
  AppRoutes.achievements,
  AppRoutes.report,
  AppRoutes.weeklyReview,
  AppRoutes.search,
  AppRoutes.thirtyDay,
  AppRoutes.money,
  AppRoutes.recovery,
  AppRoutes.recoveryHistory,
  AppRoutes.recoveryFriction,
  AppRoutes.tasks,
  AppRoutes.habits,
  AppRoutes.deen,
  AppRoutes.prayerSettings,
  AppRoutes.quran,
  AppRoutes.qibla,
  AppRoutes.mushaf,
  AppRoutes.hijri,
  AppRoutes.tasbeeh,
  AppRoutes.ramadan,
  AppRoutes.zakat,
  AppRoutes.settings,
  AppRoutes.health,
  AppRoutes.steps,
  AppRoutes.windDown,
  AppRoutes.appearance,
  AppRoutes.financeSettings,
  AppRoutes.sections,
  AppRoutes.goals,
  AppRoutes.about,
];

void main() {
  testWidgets('every screen opens on an empty database', (tester) async {
    final app = await pumpNizamApp(tester, now: DateTime(2026, 12, 9, 22));
    final router = GoRouter.of(tester.element(find.byType(HomeScreen)));

    for (final route in _routes) {
      router.go(route);
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expect(
        tester.takeException(),
        isNull,
        reason: 'opening $route on a fresh install threw',
      );
    }

    await disposeNizamApp(tester, app);
  });
}
