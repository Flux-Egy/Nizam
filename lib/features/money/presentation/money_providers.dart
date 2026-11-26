import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/money_repository.dart';
import '../domain/money.dart';

final moneyRepositoryProvider = Provider<MoneyRepository>(
  (ref) =>
      MoneyRepository(ref.watch(appDatabaseProvider), clock: ref.watch(clockProvider)),
);

/// The `yyyy-MM` key of the current month.
final currentMonthKeyProvider = Provider<String>(
  (ref) => monthKey(ref.watch(todayProvider)),
);

/// Expenses of the current month, newest first.
final monthExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final today = ref.watch(todayProvider);
  final first = DateTime(today.year, today.month);
  return ref.watch(moneyRepositoryProvider).watchExpenses(since: first);
});

/// Total spent this month, in piastres.
final monthSpentProvider = Provider<int>(
  (ref) => (ref.watch(monthExpensesProvider).value ?? const <Expense>[])
      .fold(0, (sum, e) => sum + e.amountCents),
);

/// Spending per category this month, in piastres.
final monthByCategoryProvider = Provider<Map<ExpenseCategory, int>>((ref) {
  final byCategory = <ExpenseCategory, int>{};
  for (final e in ref.watch(monthExpensesProvider).value ?? const <Expense>[]) {
    byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amountCents;
  }
  return byCategory;
});

final budgetsProvider = StreamProvider<List<Budget>>(
  (ref) => ref
      .watch(moneyRepositoryProvider)
      .watchBudgets(ref.watch(currentMonthKeyProvider)),
);

/// The overall monthly budget, or null when none is set.
final overallBudgetProvider = Provider<Budget?>(
  (ref) => (ref.watch(budgetsProvider).value ?? const <Budget>[])
      .where((b) => b.category == null)
      .firstOrNull,
);

final savingsGoalsProvider = StreamProvider<List<SavingsGoal>>(
  (ref) => ref.watch(moneyRepositoryProvider).watchGoals(),
);

/// Unsettled debts, due soonest first.
final openDebtsProvider = Provider<List<Debt>>(
  (ref) => [
    for (final d in ref.watch(debtsProvider).value ?? const <Debt>[])
      if (!d.isSettled) d,
  ],
);

final debtsProvider = StreamProvider<List<Debt>>(
  (ref) => ref.watch(moneyRepositoryProvider).watchDebts(),
);

/// First day of the current budget period: the month, or the week when the
/// budget is weekly.
final periodStartProvider = Provider<DateTime>((ref) {
  final today = ref.watch(todayProvider);
  final settings = ref.watch(settingsProvider);
  return settings.budgetMode == BudgetMode.weekly
      ? weekStart(today, settings.weekStartDay)
      : DateTime(today.year, today.month);
});

/// Expenses inside the current budget period.
final periodExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final from = ref.watch(periodStartProvider);
  return ref.watch(moneyRepositoryProvider).watchExpenses(since: from);
});

/// Spent in the current budget period, in piastres.
final periodSpentProvider = Provider<int>(
  (ref) => (ref.watch(periodExpensesProvider).value ?? const <Expense>[])
      .fold(0, (sum, e) => sum + e.amountCents),
);

/// Spent per category in the current budget period.
final periodByCategoryProvider = Provider<Map<ExpenseCategory, int>>((ref) {
  final byCategory = <ExpenseCategory, int>{};
  for (final e in ref.watch(periodExpensesProvider).value ?? const <Expense>[]) {
    byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amountCents;
  }
  return byCategory;
});

/// The budget for the current period in piastres, or null when none applies
/// (budget mode off, or no amount set).
final periodBudgetCentsProvider = Provider<int?>((ref) {
  final settings = ref.watch(settingsProvider);
  switch (settings.budgetMode) {
    case BudgetMode.none:
      return null;
    case BudgetMode.weekly:
      return settings.weeklyBudgetCents > 0 ? settings.weeklyBudgetCents : null;
    case BudgetMode.monthly:
      return ref.watch(overallBudgetProvider)?.amountCents;
  }
});
