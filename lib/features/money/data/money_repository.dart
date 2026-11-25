import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../domain/money.dart';

/// Expenses, budgets, savings goals and debts in the local database.
class MoneyRepository {
  MoneyRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  DateTime _now() => _clock().toUtc();

  // ── Expenses ──────────────────────────────────────────────────────────

  Stream<List<Expense>> watchExpenses({required DateTime since}) {
    final from = dayKey(since);
    final query = _db.select(_db.expenses)
      ..where((e) => e.deletedAt.isNull() & e.day.isBiggerOrEqualValue(from))
      ..orderBy([
        (e) => OrderingTerm.desc(e.day),
        (e) => OrderingTerm.desc(e.createdAt),
      ]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Expense(
            id: r.id,
            day: parseDayKey(r.day),
            amountCents: r.amountCents,
            category: r.category,
            note: r.note,
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> addExpense(Expense expense) async {
    final now = _now();
    await _db
        .into(_db.expenses)
        .insert(
          ExpensesCompanion.insert(
            id: expense.id,
            createdAt: now,
            updatedAt: now,
            day: dayKey(expense.day),
            amountCents: expense.amountCents,
            category: expense.category,
            note: Value(expense.note),
          ),
        );
  }

  Future<void> deleteExpense(String id) {
    final now = _now();
    return (_db.update(_db.expenses)..where((e) => e.id.equals(id))).write(
      ExpensesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }

  // ── Budgets ───────────────────────────────────────────────────────────

  Stream<List<Budget>> watchBudgets(String month) {
    final query = _db.select(_db.budgets)
      ..where((b) => b.deletedAt.isNull() & b.month.equals(month));
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Budget(month: r.month, category: r.category, amountCents: r.amountCents),
      ],
    );
  }

  /// Sets (or replaces) the budget for its month and category; a category
  /// of null is the overall budget.
  Future<void> setBudget(Budget budget) async {
    final now = _now();
    await _db
        .into(_db.budgets)
        .insert(
          BudgetsCompanion.insert(
            id: budget.id,
            createdAt: now,
            updatedAt: now,
            month: budget.month,
            category: Value(budget.category),
            amountCents: budget.amountCents,
          ),
          onConflict: DoUpdate(
            (old) => BudgetsCompanion(
              updatedAt: Value(now),
              isDirty: const Value(true),
              amountCents: Value(budget.amountCents),
            ),
          ),
        );
  }

  // ── Savings goals ─────────────────────────────────────────────────────

  Stream<List<SavingsGoal>> watchGoals() {
    final query = _db.select(_db.savingsGoals)
      ..where((g) => g.deletedAt.isNull())
      ..orderBy([(g) => OrderingTerm.asc(g.createdAt)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          SavingsGoal(
            id: r.id,
            name: r.name,
            targetCents: r.targetCents,
            savedCents: r.savedCents,
            isDone: r.isDone,
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> saveGoal(SavingsGoal goal) async {
    final now = _now();
    await _db
        .into(_db.savingsGoals)
        .insert(
          SavingsGoalsCompanion(
            id: Value(goal.id),
            createdAt: Value(goal.createdAt.toUtc()),
            updatedAt: Value(now),
            isDirty: const Value(true),
            name: Value(goal.name),
            targetCents: Value(goal.targetCents),
            savedCents: Value(goal.savedCents),
            isDone: Value(goal.isDone),
          ),
          onConflict: DoUpdate(
            (_) => SavingsGoalsCompanion(
              updatedAt: Value(now),
              isDirty: const Value(true),
              name: Value(goal.name),
              targetCents: Value(goal.targetCents),
              savedCents: Value(goal.savedCents),
              isDone: Value(goal.isDone),
            ),
          ),
        );
  }

  Future<void> deleteGoal(String id) {
    final now = _now();
    return (_db.update(_db.savingsGoals)..where((g) => g.id.equals(id)))
        .write(
          SavingsGoalsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
  }

  // ── Debts ─────────────────────────────────────────────────────────────

  Stream<List<Debt>> watchDebts() {
    final query = _db.select(_db.debts)
      ..where((d) => d.deletedAt.isNull())
      ..orderBy([
        (d) => OrderingTerm.asc(d.isSettled),
        (d) => OrderingTerm.asc(d.dueDay),
        (d) => OrderingTerm.desc(d.createdAt),
      ]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          Debt(
            id: r.id,
            person: r.person,
            direction: r.direction,
            amountCents: r.amountCents,
            note: r.note,
            dueDay: r.dueDay == null ? null : parseDayKey(r.dueDay!),
            isSettled: r.isSettled,
            createdAt: r.createdAt.toLocal(),
          ),
      ],
    );
  }

  Future<void> saveDebt(Debt debt) async {
    final now = _now();
    await _db
        .into(_db.debts)
        .insert(
          DebtsCompanion(
            id: Value(debt.id),
            createdAt: Value(debt.createdAt.toUtc()),
            updatedAt: Value(now),
            isDirty: const Value(true),
            person: Value(debt.person),
            direction: Value(debt.direction),
            amountCents: Value(debt.amountCents),
            note: Value(debt.note),
            dueDay: Value(debt.dueDay == null ? null : dayKey(debt.dueDay!)),
            isSettled: Value(debt.isSettled),
          ),
          onConflict: DoUpdate(
            (_) => DebtsCompanion(
              updatedAt: Value(now),
              isDirty: const Value(true),
              person: Value(debt.person),
              direction: Value(debt.direction),
              amountCents: Value(debt.amountCents),
              note: Value(debt.note),
              dueDay: Value(debt.dueDay == null ? null : dayKey(debt.dueDay!)),
              isSettled: Value(debt.isSettled),
            ),
          ),
        );
  }

  Future<void> deleteDebt(String id) {
    final now = _now();
    return (_db.update(_db.debts)..where((d) => d.id.equals(id))).write(
      DebtsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }
}
