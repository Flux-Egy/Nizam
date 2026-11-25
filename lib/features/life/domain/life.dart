/// A book on the reading list.
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.author = '',
    this.totalPages = 0,
    this.currentPage = 0,
  });

  final String id;
  final String title;
  final String author;
  final int totalPages;
  final int currentPage;
  final BookStatus status;
  final DateTime createdAt;

  /// 0 … 1, or 0 when the page count is unknown.
  double get progress =>
      totalPages <= 0 ? 0 : (currentPage / totalPages).clamp(0, 1);

  Book copyWith({
    String? id,
    String? title,
    String? author,
    int? totalPages,
    int? currentPage,
    BookStatus? status,
  }) => Book(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    totalPages: totalPages ?? this.totalPages,
    currentPage: currentPage ?? this.currentPage,
    status: status ?? this.status,
    createdAt: createdAt,
  );
}

enum BookStatus { want, reading, done }

/// A quick captured idea, before it becomes anything.
class Idea {
  const Idea({required this.id, required this.text, required this.createdAt});

  final String id;
  final String text;
  final DateTime createdAt;
}

/// A planned meal for one slot of one day.
class PlannedMeal {
  const PlannedMeal({
    required this.id,
    required this.day,
    required this.slot,
    required this.name,
  });

  final String id;
  final DateTime day;

  /// 0 breakfast, 1 lunch, 2 dinner, 3 snack.
  final int slot;
  final String name;
}

/// One line on the grocery list.
class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.name,
    required this.createdAt,
    this.isDone = false,
  });

  final String id;
  final String name;
  final bool isDone;
  final DateTime createdAt;

  GroceryItem copyWith({bool? isDone}) => GroceryItem(
    id: id,
    name: name,
    isDone: isDone ?? this.isDone,
    createdAt: createdAt,
  );
}

/// A yearly goal, automatically split into monthly and weekly targets.
class YearlyGoal {
  const YearlyGoal({
    required this.id,
    required this.title,
    required this.year,
    required this.target,
    required this.createdAt,
    this.unit = '',
    this.current = 0,
  });

  final String id;
  final String title;
  final int year;
  final int target;
  final String unit;
  final int current;
  final DateTime createdAt;

  /// The monthly slice of the target.
  int get monthlyTarget => (target / 12).ceil();

  /// The weekly slice of the target.
  int get weeklyTarget => (target / 52).ceil();

  /// Where you should be by [today] if progress were perfectly even.
  int expectedBy(DateTime today) {
    if (target <= 0) return 0;
    final start = DateTime(year);
    final end = DateTime(year + 1);
    if (today.isBefore(start)) return 0;
    if (!today.isBefore(end)) return target;
    final elapsed = today.difference(start).inDays + 1;
    final total = end.difference(start).inDays;
    return (target * elapsed / total).round();
  }

  YearlyGoal copyWith({
    String? title,
    int? target,
    String? unit,
    int? current,
  }) => YearlyGoal(
    id: id,
    title: title ?? this.title,
    year: year,
    target: target ?? this.target,
    unit: unit ?? this.unit,
    current: current ?? this.current,
    createdAt: createdAt,
  );
}
