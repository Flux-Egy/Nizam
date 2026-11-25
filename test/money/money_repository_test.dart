import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/money/data/money_repository.dart';
import 'package:nizam/features/money/domain/money.dart';

import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 10);

  late MoneyRepository repo;

  setUp(() {
    repo = MoneyRepository(createTestDatabase(), clock: () => now);
  });

  test('expenses are watched newest first, filtered by since', () async {
    await repo.addExpense(
      Expense(
        id: 'e1',
        day: DateTime(2026, 1, 14),
        amountCents: 2500,
        category: ExpenseCategory.food,
        createdAt: now,
      ),
    );
    await repo.addExpense(
      Expense(
        id: 'e2',
        day: DateTime(2025, 12, 31),
        amountCents: 9000,
        category: ExpenseCategory.bills,
        createdAt: now,
      ),
    );

    final january = await repo
        .watchExpenses(since: DateTime(2026, 1))
        .first;
    expect(january.map((e) => e.id), ['e1']);
    expect(january.single.amountCents, 2500);

    final everything = await repo
        .watchExpenses(since: DateTime(2025, 12, 1))
        .first;
    expect(everything.map((e) => e.id), ['e1', 'e2']);
  });

  test('deleting an expense hides it', () async {
    await repo.addExpense(
      Expense(
        id: 'e1',
        day: DateTime(2026, 1, 14),
        amountCents: 100,
        category: ExpenseCategory.other,
        createdAt: now,
      ),
    );
    await repo.deleteExpense('e1');
    expect(await repo.watchExpenses(since: DateTime(2026)).first, isEmpty);
  });

  test('setting a budget again overwrites it', () async {
    await repo.setBudget(Budget(month: '2026-01', amountCents: 100000));
    await repo.setBudget(Budget(month: '2026-01', amountCents: 150000));
    final budgets = await repo.watchBudgets('2026-01').first;
    expect(budgets.single.amountCents, 150000);
    expect(budgets.single.category, isNull);
  });

  test('saving a goal again updates progress', () async {
    final goal = SavingsGoal(
      id: 'g1',
      name: 'Phone',
      targetCents: 2000000,
      createdAt: now,
    );
    await repo.saveGoal(goal);
    await repo.saveGoal(goal.copyWith(savedCents: 500000));
    final goals = await repo.watchGoals().first;
    expect(goals.single.savedCents, 500000);
    expect(goals.single.progress, 0.25);
  });

  test('settling a debt keeps it but flags it', () async {
    final debt = Debt(
      id: 'd1',
      person: 'Omar',
      direction: DebtDirection.iOwe,
      amountCents: 5000,
      createdAt: now,
    );
    await repo.saveDebt(debt);
    await repo.saveDebt(debt.copyWith(isSettled: true));
    final debts = await repo.watchDebts().first;
    expect(debts.single.isSettled, isTrue);
  });

  test('formatCents groups thousands and trims piastres', () {
    expect(formatCents(123456), '1,234.56');
    expect(formatCents(100000), '1,000');
    expect(formatCents(1050), '10.5');
  });

  test('monthKey is yyyy-MM', () {
    expect(monthKey(DateTime(2026, 1, 14)), '2026-01');
    expect(monthKey(DateTime(2026, 11, 30)), '2026-11');
  });
}
