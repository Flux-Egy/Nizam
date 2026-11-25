import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moneyTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showExpenseEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.moneyAddExpense),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: const [
          _BudgetCard(),
          SizedBox(height: 12),
          _CategoriesCard(),
          SizedBox(height: 12),
          _GoalsCard(),
          SizedBox(height: 12),
          _DebtsCard(),
          SizedBox(height: 12),
          _RecentExpensesCard(),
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
    final spent = ref.watch(monthSpentProvider);
    final budget = ref.watch(overallBudgetProvider);
    final progress = budget == null || budget.amountCents == 0
        ? 0.0
        : (spent / budget.amountCents).clamp(0.0, 1.0);
    final over = budget != null && spent > budget.amountCents;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: l10n.moneyThisMonth, icon: Icons.calendar_month_rounded),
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
                      budget == null
                          ? l10n.moneyNoBudget
                          : over
                          ? l10n.moneyOverBudget(formatCents(spent - budget.amountCents))
                          : l10n.moneyBudgetLeft(formatCents(budget.amountCents - spent)),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: over ? colors.red : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.moneySetBudget,
                icon: Icon(
                  budget == null ? Icons.add_chart_rounded : Icons.edit_rounded,
                  color: colors.green,
                ),
                onPressed: () => showBudgetEditor(context, current: budget),
              ),
            ],
          ),
          if (budget != null) ...[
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
    final byCategory = ref.watch(monthByCategoryProvider);
    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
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
                                formatCents(e.value),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: total == 0 ? 0 : e.value / total,
                            minHeight: 4,
                            borderRadius: BorderRadius.circular(2),
                            color: context.colors.green,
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
