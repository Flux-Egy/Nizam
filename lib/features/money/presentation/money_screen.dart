import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/money.dart';
import 'money_labels.dart';
import 'money_providers.dart';
import 'money_sheets.dart';

/// The money module: this month's budget, spending by category, savings
/// goals and debts.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final settingsButton = IconButton(
      tooltip: l10n.financeSettingsTitle,
      icon: const Icon(Icons.tune_rounded),
      onPressed: () => context.push(AppRoutes.financeSettings),
    );
    if (!settings.moneyEnabled) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.moneyTitle),
          actions: [settingsButton],
        ),
        body: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: l10n.moneyDisabled,
        ),
      );
    }
    final showBudget =
        settings.moneyShowBudget && settings.budgetMode != BudgetMode.none;
    final cards = <Widget>[
      if (showBudget) const _BudgetCard(),
      if (settings.moneyShowChart) const _CategoriesCard(),
      if (settings.moneyShowGoals) const _GoalsCard(),
      if (settings.moneyShowDebts) const _DebtsCard(),
      if (settings.moneyShowRecent) const _RecentExpensesCard(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moneyTitle), actions: [settingsButton]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showExpenseEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.moneyAddExpense),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            cards[i],
          ],
        ],
      ),
    );
  }
}

class _BudgetCard extends ConsumerWidget {
  const _BudgetCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final weekly = ref.watch(
      settingsProvider.select((s) => s.budgetMode == BudgetMode.weekly),
    );
    final spent = ref.watch(periodSpentProvider);
    final budgetCents = ref.watch(periodBudgetCentsProvider);
    final monthly = ref.watch(overallBudgetProvider);
    final progress = budgetCents == null || budgetCents == 0
        ? 0.0
        : (spent / budgetCents).clamp(0.0, 1.0);
    final over = budgetCents != null && spent > budgetCents;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: weekly ? l10n.moneyThisWeek : l10n.moneyThisMonth,
            icon: Icons.calendar_month_rounded,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatCents(spent),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      budgetCents == null
                          ? l10n.moneyNoBudget
                          : over
                          ? l10n.moneyOverBudget(formatCents(spent - budgetCents))
                          : l10n.moneyBudgetLeft(formatCents(budgetCents - spent)),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: over ? colors.red : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: weekly ? l10n.moneySetWeeklyBudget : l10n.moneySetBudget,
                icon: Icon(
                  budgetCents == null ? Icons.add_chart_rounded : Icons.edit_rounded,
                  color: colors.green,
                ),
                onPressed: () => showBudgetEditor(
                  context,
                  current: monthly,
                  weekly: weekly,
                ),
              ),
            ],
          ),
          if (budgetCents != null) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: over ? colors.red : colors.green,
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoriesCard extends ConsumerWidget {
  const _CategoriesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final byCategory = ref.watch(periodByCategoryProvider);
    final limits = ref.watch(settingsProvider.select((s) => s.categoryBudgets));
    final entries = [
      for (final c in ExpenseCategory.values)
        if ((byCategory[c] ?? 0) > 0 || limits.containsKey(c.name))
          MapEntry(c, byCategory[c] ?? 0),
    ]..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold(0, (sum, e) => sum + e.value);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: l10n.moneyByCategory, icon: Icons.pie_chart_rounded),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            Text(
              l10n.moneyNoExpenses,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(e.key.icon, size: 20, color: context.colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(e.key.label(l10n))),
                              Text(
                                limits.containsKey(e.key.name)
                                    ? '${formatCents(e.value)} / ${formatCents(limits[e.key.name]!)}'
                                    : formatCents(e.value),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color:
                                      (limits[e.key.name] ?? 1 << 40) < e.value
                                      ? context.colors.red
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: limits.containsKey(e.key.name)
                                ? (e.value / limits[e.key.name]!).clamp(0.0, 1.0)
                                : total == 0
                                ? 0
                                : e.value / total,
                            minHeight: 4,
                            borderRadius: BorderRadius.circular(2),
                            color: (limits[e.key.name] ?? 1 << 40) < e.value
                                ? context.colors.red
                                : context.colors.green,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _GoalsCard extends ConsumerWidget {
  const _GoalsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final goals = ref.watch(savingsGoalsProvider).value ?? const <SavingsGoal>[];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionHeader(title: l10n.moneyGoals, icon: Icons.savings_rounded),
              ),
              IconButton(
                tooltip: l10n.moneyAddGoal,
                icon: const Icon(Icons.add_rounded),
                onPressed: () => showGoalEditor(context),
              ),
            ],
          ),
          if (goals.isEmpty)
            Text(
              l10n.moneyNoGoals,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final goal in goals)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ProgressRingCheck(progress: goal.progress, done: goal.isDone),
                title: Text(goal.name),
                subtitle: Text(
                  l10n.moneyGoalProgress(
                    formatCents(goal.savedCents),
                    formatCents(goal.targetCents),
                  ),
                ),
                trailing: goal.isDone
                    ? null
                    : IconButton(
                        tooltip: l10n.moneyGoalAdd,
                        icon: const Icon(Icons.add_card_rounded),
                        onPressed: () => showContributionEditor(context, goal: goal),
                      ),
                onLongPress: () => showGoalEditor(context, goal: goal),
              ),
        ],
      ),
    );
  }
}

/// Small ring showing a goal's progress; a check once it is done.
class ProgressRingCheck extends StatelessWidget {
  const ProgressRingCheck({super.key, required this.progress, required this.done});

  final double progress;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: done ? 1 : progress,
            color: done ? colors.success : colors.green,
            backgroundColor: colors.green.withValues(alpha: 0.15),
          ),
          if (done)
            Icon(Icons.check_rounded, size: 20, color: colors.success)
          else
            Text(
              '${(progress * 100).round()}%',
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
            ),
        ],
      ),
    );
  }
}

class _DebtsCard extends ConsumerWidget {
  const _DebtsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final debts = ref.watch(openDebtsProvider);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionHeader(title: l10n.moneyDebts, icon: Icons.handshake_rounded),
              ),
              IconButton(
                tooltip: l10n.moneyAddDebt,
                icon: const Icon(Icons.add_rounded),
                onPressed: () => showDebtEditor(context),
              ),
            ],
          ),
          if (debts.isEmpty)
            Text(
              l10n.moneyNoDebts,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final debt in debts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  debt.direction == DebtDirection.owedToMe
                      ? Icons.call_received_rounded
                      : Icons.call_made_rounded,
                  color: debt.direction == DebtDirection.owedToMe
                      ? context.colors.success
                      : context.colors.red,
                ),
                title: Text(debt.person),
                subtitle: Text(
                  [
                    debt.direction.label(l10n),
                    formatCents(debt.amountCents),
                    if (debt.dueDay != null)
                      l10n.moneyDue(debt.dueDay!.day.toString()),
                  ].join(' · '),
                ),
                trailing: IconButton(
                  tooltip: l10n.moneySettle,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  onPressed: () => ref
                      .read(moneyRepositoryProvider)
                      .saveDebt(debt.copyWith(isSettled: true)),
                ),
                onLongPress: () => showDebtEditor(context, debt: debt),
              ),
        ],
      ),
    );
  }
}

class _RecentExpensesCard extends ConsumerWidget {
  const _RecentExpensesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final expenses = ref.watch(monthExpensesProvider).value ?? const <Expense>[];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: l10n.moneyRecent, icon: Icons.receipt_rounded),
          const SizedBox(height: 4),
          if (expenses.isEmpty)
            EmptyState(
              icon: Icons.payments_outlined,
              title: l10n.moneyNoExpenses,
            )
          else
            for (final expense in expenses.take(20))
              Dismissible(
                key: ValueKey(expense.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Icon(Icons.delete_outline_rounded, color: context.colors.red),
                ),
                onDismissed: (_) async {
                  final messenger = ScaffoldMessenger.of(context);
                  await ref.read(moneyRepositoryProvider).deleteExpense(expense.id);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.moneyExpenseDeleted),
                      action: SnackBarAction(
                        label: l10n.undo,
                        onPressed: () =>
                            ref.read(moneyRepositoryProvider).addExpense(expense),
                      ),
                    ),
                  );
                },
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(expense.category.icon, color: context.colors.green),
                  title: Text(
                    expense.note.isEmpty
                        ? expense.category.label(l10n)
                        : expense.note,
                  ),
                  subtitle: Text(
                    '${expense.day.day}/${expense.day.month} · ${expense.category.label(l10n)}',
                  ),
                  trailing: Text(
                    formatCents(expense.amountCents),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
