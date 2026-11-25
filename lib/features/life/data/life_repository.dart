import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../domain/life.dart';

/// Books, ideas, meal plans, groceries and yearly goals: the small personal
/// lists that do not belong to any health or study feature.
class LifeRepository {
  LifeRepository(this._db);
  final AppDatabase _db;

  // ── Books ────────────────────────────────────────────────────────────────

  Stream<List<Book>> watchBooks() =>
      (_db.select(
        _db.books,
      )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch().map(
        (rows) => [
          for (final r in rows)
            if (r.deletedAt == null)
              Book(
                id: r.id,
                title: r.title,
                author: r.author,
                totalPages: r.totalPages,
                currentPage: r.currentPage,
                status: BookStatus.values[r.status.clamp(0, 2)],
                createdAt: r.createdAt,
              ),
        ],
      );

  Future<Book> saveBook(Book book) async {
    final now = DateTime.now();
    if (book.id.isEmpty) {
      book = book.copyWith(id: newId());
    }
    await _db
        .into(_db.books)
        .insertOnConflictUpdate(
          BooksCompanion(
            id: Value(book.id),
            title: Value(book.title),
            author: Value(book.author),
            totalPages: Value(book.totalPages),
            currentPage: Value(book.currentPage),
            status: Value(book.status.index),
            createdAt: Value(book.createdAt),
            updatedAt: Value(now),
            deletedAt: const Value(null),
            isDirty: const Value(true),
          ),
        );
    return book;
  }

  Future<void> deleteBook(String id) {
    final now = DateTime.now();
    return (_db.update(_db.books)..where((t) => t.id.equals(id))).write(
      BooksCompanion(updatedAt: Value(now), deletedAt: Value(now)),
    );
  }

  // ── Ideas ────────────────────────────────────────────────────────────────

  Stream<List<Idea>> watchIdeas() =>
      (_db.select(
        _db.ideas,
      )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch().map(
        (rows) => [
          for (final r in rows)
            if (r.deletedAt == null)
              Idea(id: r.id, text: r.body, createdAt: r.createdAt),
        ],
      );

  Future<Idea> addIdea(String text) async {
    final idea = Idea(id: newId(), text: text, createdAt: DateTime.now());
    await _db
        .into(_db.ideas)
        .insertOnConflictUpdate(
          IdeasCompanion(
            id: Value(idea.id),
            body: Value(idea.text),
            createdAt: Value(idea.createdAt),
            updatedAt: Value(DateTime.now()),
            isDirty: const Value(true),
          ),
        );
    return idea;
  }

  Future<void> deleteIdea(String id) {
    final now = DateTime.now();
    return (_db.update(_db.ideas)..where((t) => t.id.equals(id))).write(
      IdeasCompanion(updatedAt: Value(now), deletedAt: Value(now)),
    );
  }

  // ── Meal plans ───────────────────────────────────────────────────────────

  /// The plan for the seven days starting at [weekStart].
  Stream<List<PlannedMeal>> watchMealPlan(DateTime weekStart) =>
      (_db.select(_db.mealPlans)..where(
            (t) =>
                t.deletedAt.isNull() &
                t.day.isBetweenValues(
                  dayKey(weekStart),
                  dayKey(addDays(weekStart, 6)),
                ),
          ))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                PlannedMeal(
                  id: r.id,
                  day: parseDayKey(r.day),
                  slot: r.slot,
                  name: r.name,
                ),
            ],
          );

  Future<void> planMeal(DateTime day, int slot, String name) async {
    final now = DateTime.now();
    final existing =
        await (_db.select(_db.mealPlans)..where(
              (t) =>
                  t.day.equals(dayKey(day)) &
                  t.slot.equals(slot) &
                  t.deletedAt.isNull(),
            ))
            .get();
    for (final row in existing) {
      await (_db.update(
        _db.mealPlans,
      )..where((t) => t.id.equals(row.id))).write(
        MealPlansCompanion(updatedAt: Value(now), deletedAt: Value(now)),
      );
    }
    if (name.trim().isEmpty) return;
    await _db
        .into(_db.mealPlans)
        .insertOnConflictUpdate(
          MealPlansCompanion(
            id: Value(newId()),
            day: Value(dayKey(day)),
            slot: Value(slot),
            name: Value(name.trim()),
            createdAt: Value(now),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
  }

  // ── Grocery list ─────────────────────────────────────────────────────────

  Stream<List<GroceryItem>> watchGroceries() =>
      (_db.select(_db.groceryItems)..orderBy([
            (t) => OrderingTerm.asc(t.isDone),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                if (r.deletedAt == null)
                  GroceryItem(
                    id: r.id,
                    name: r.name,
                    isDone: r.isDone,
                    createdAt: r.createdAt,
                  ),
            ],
          );

  Future<void> addGroceryItem(String name) async {
    final now = DateTime.now();
    await _db
        .into(_db.groceryItems)
        .insertOnConflictUpdate(
          GroceryItemsCompanion(
            id: Value(newId()),
            name: Value(name.trim()),
            createdAt: Value(now),
            updatedAt: Value(now),
            isDirty: const Value(true),
          ),
        );
  }

  Future<void> toggleGroceryItem(GroceryItem item) async {
    await _db
        .into(_db.groceryItems)
        .insertOnConflictUpdate(
          GroceryItemsCompanion(
            id: Value(item.id),
            name: Value(item.name),
            isDone: Value(!item.isDone),
            createdAt: Value(item.createdAt),
            updatedAt: Value(DateTime.now()),
            isDirty: const Value(true),
          ),
        );
  }

  /// Clears the ticked items, after a shopping run.
  Future<void> clearDoneGroceries() async {
    final rows = await (_db.select(
      _db.groceryItems,
    )..where((t) => t.isDone.equals(true) & t.deletedAt.isNull())).get();
    final now = DateTime.now();
    for (final row in rows) {
      await (_db.update(
        _db.groceryItems,
      )..where((t) => t.id.equals(row.id))).write(
        GroceryItemsCompanion(updatedAt: Value(now), deletedAt: Value(now)),
      );
    }
  }

  // ── Yearly goals ─────────────────────────────────────────────────────────

  Stream<List<YearlyGoal>> watchYearlyGoals(int year) =>
      (_db.select(
        _db.yearlyGoals,
      )..where((t) => t.year.equals(year) & t.deletedAt.isNull())).watch().map(
        (rows) => [
          for (final r in rows)
            YearlyGoal(
              id: r.id,
              title: r.title,
              year: r.year,
              target: r.target,
              unit: r.unit,
              current: r.current,
              createdAt: r.createdAt,
            ),
        ],
      );

  Future<void> saveYearlyGoal(YearlyGoal goal) async {
    final now = DateTime.now();
    await _db
        .into(_db.yearlyGoals)
        .insertOnConflictUpdate(
          YearlyGoalsCompanion(
            id: Value(goal.id.isEmpty ? newId() : goal.id),
            title: Value(goal.title),
            year: Value(goal.year),
            target: Value(goal.target),
            unit: Value(goal.unit),
            current: Value(goal.current),
            createdAt: Value(goal.createdAt),
            updatedAt: Value(now),
            deletedAt: const Value(null),
            isDirty: const Value(true),
          ),
        );
  }

  Future<void> deleteYearlyGoal(String id) {
    final now = DateTime.now();
    return (_db.update(_db.yearlyGoals)..where((t) => t.id.equals(id))).write(
      YearlyGoalsCompanion(updatedAt: Value(now), deletedAt: Value(now)),
    );
  }

  // ── Shared ───────────────────────────────────────────────────────────────
}
