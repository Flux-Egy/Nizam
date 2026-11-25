import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/life/data/life_repository.dart';
import 'package:nizam/features/life/domain/life.dart';

void main() {
  late AppDatabase db;
  late LifeRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = LifeRepository(db);
  });

  tearDown(() => db.close());

  test('books: save, update progress, soft-delete', () async {
    final book = await repo.saveBook(
      Book(
        id: '',
        title: 'Atomic Habits',
        totalPages: 300,
        status: BookStatus.reading,
        createdAt: DateTime(2026),
      ),
    );
    await repo.saveBook(book.copyWith(currentPage: 120));
    var books = await repo.watchBooks().first;
    expect(books.single.currentPage, 120);
    expect(books.single.progress, closeTo(0.4, 0.001));

    await repo.deleteBook(books.single.id);
    books = await repo.watchBooks().first;
    expect(books, isEmpty);
  });

  test('ideas: capture and delete', () async {
    await repo.addIdea('build a boat');
    var ideas = await repo.watchIdeas().first;
    expect(ideas.single.text, 'build a boat');
    await repo.deleteIdea(ideas.single.id);
    ideas = await repo.watchIdeas().first;
    expect(ideas, isEmpty);
  });

  test('meal plan: one entry per slot, replaceable, week window', () async {
    final weekStart = DateTime(2026, 11, 21); // Saturday
    await repo.planMeal(weekStart, 0, 'ful');
    await repo.planMeal(weekStart, 0, 'eggs'); // replaces, not duplicates
    await repo.planMeal(DateTime(2026, 11, 30), 0, 'outside the week');
    final meals = await repo.watchMealPlan(weekStart).first;
    expect(meals.single.name, 'eggs');
  });

  test('groceries: add, toggle, clear done', () async {
    await repo.addGroceryItem('milk');
    await repo.addGroceryItem('bread');
    var items = await repo.watchGroceries().first;
    await repo.toggleGroceryItem(items.firstWhere((g) => g.name == 'milk'));
    await repo.clearDoneGroceries();
    items = await repo.watchGroceries().first;
    expect(items.single.name, 'bread');
  });

  group('YearlyGoal pacing', () {
    test('splits into monthly and weekly targets', () {
      final goal = YearlyGoal(
        id: 'g',
        title: 'Read',
        year: 2026,
        target: 120,
        createdAt: DateTime(2026),
      );
      expect(goal.monthlyTarget, 10);
      expect(goal.weeklyTarget, 3); // 120/52 rounds up
    });

    test('expected pace follows the day of year', () {
      final goal = YearlyGoal(
        id: 'g',
        title: 'Read',
        year: 2026,
        target: 365,
        createdAt: DateTime(2026),
      );
      expect(goal.expectedBy(DateTime(2025, 12, 31)), 0);
      expect(goal.expectedBy(DateTime(2026, 1, 1)), 1);
      expect(goal.expectedBy(DateTime(2027, 1, 1)), 365);
    });
  });
}
