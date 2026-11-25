import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../data/life_repository.dart';
import '../domain/life.dart';

final lifeRepositoryProvider = Provider<LifeRepository>(
  (ref) => LifeRepository(ref.watch(appDatabaseProvider)),
);

final booksProvider = StreamProvider<List<Book>>(
  (ref) => ref.watch(lifeRepositoryProvider).watchBooks(),
);

final ideasProvider = StreamProvider<List<Idea>>(
  (ref) => ref.watch(lifeRepositoryProvider).watchIdeas(),
);

/// The Saturday the meal planner is showing; defaults to this week.
final mealPlanWeekProvider = NotifierProvider<MealPlanWeekNotifier, DateTime>(
  MealPlanWeekNotifier.new,
);

class MealPlanWeekNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final today = ref.watch(todayProvider);
    // Saturday is the first day of the week, like the rest of the app.
    return addDays(today, -((today.weekday + 1) % 7));
  }

  /// Moves the shown week by [days] (±7 in practice).
  void shift(int days) => state = addDays(state, days);
}

final mealPlanProvider = StreamProvider<List<PlannedMeal>>(
  (ref) => ref
      .watch(lifeRepositoryProvider)
      .watchMealPlan(ref.watch(mealPlanWeekProvider)),
);

final groceriesProvider = StreamProvider<List<GroceryItem>>(
  (ref) => ref.watch(lifeRepositoryProvider).watchGroceries(),
);

final yearlyGoalsProvider = StreamProvider<List<YearlyGoal>>(
  (ref) => ref
      .watch(lifeRepositoryProvider)
      .watchYearlyGoals(ref.watch(todayProvider).year),
);
