/// Money module: daily expenses, a monthly budget, savings goals and debts.
///
/// All amounts are stored as integer piastres (`amountCents`) so nothing is
/// ever lost to floating-point rounding; divide by 100 for pounds.
library;

/// What an expense was for. Stored by name in the database.
enum ExpenseCategory {
  food,
  transport,
  education,
  entertainment,
  bills,
  clothes,
  health,
  other,
}

/// Who owes whom.
enum DebtDirection {
  /// They owe me.
  owedToMe,

  /// I owe them.
  iOwe,
}

/// Pounds to piastres.
int centsOf(double egp) => (egp * 100).round();

/// Piastres to pounds.
double egpOf(int cents) => cents / 100;

/// Formats piastres as pounds without a currency symbol, e.g. `1,234.5`.
String formatCents(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final pounds = abs ~/ 100;
  final rem = abs % 100;
  final grouped = _groupThousands(pounds);
  final fraction = rem == 0
      ? ''
      : rem % 10 == 0
      ? '.${rem ~/ 10}'
      : '.${rem.toString().padLeft(2, '0')}';
  return '${negative ? '-' : ''}$grouped$fraction';
}

String _groupThousands(int n) {
  final digits = n.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
  }
  return buffer.toString();
}

/// `yyyy-MM` key of the month containing [day].
String monthKey(DateTime day) {
  final y = day.year.toString().padLeft(4, '0');
  final m = day.month.toString().padLeft(2, '0');
  return '$y-$m';
}

/// Midnight at the start of the week containing [day], where weeks begin on
/// [weekStartDay] (`DateTime.weekday`: Monday = 1 … Sunday = 7).
DateTime weekStart(DateTime day, int weekStartDay) {
  final date = DateTime(day.year, day.month, day.day);
  final offset = (date.weekday - weekStartDay) % 7;
  return date.subtract(Duration(days: offset));
}

class Expense {
  const Expense({
    required this.id,
    required this.day,
    required this.amountCents,
    required this.category,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final DateTime day;
  final int amountCents;
  final ExpenseCategory category;
  final String note;
  final DateTime createdAt;

  Expense copyWith({
    DateTime? day,
    int? amountCents,
    ExpenseCategory? category,
    String? note,
  }) => Expense(
    id: id,
    day: day ?? this.day,
    amountCents: amountCents ?? this.amountCents,
    category: category ?? this.category,
    note: note ?? this.note,
    createdAt: createdAt,
  );
}

/// The spending limit for one month, either overall (category is null) or
/// for one category. The id is deterministic (`<month>_<category|all>`).
class Budget {
  const Budget({required this.month, this.category, required this.amountCents});

  /// `yyyy-MM`.
  final String month;
  final ExpenseCategory? category;
  final int amountCents;

  String get id => '${month}_${category?.name ?? 'all'}';
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetCents,
    required this.createdAt,
    this.savedCents = 0,
    this.isDone = false,
  });

  final String id;
  final String name;
  final int targetCents;
  final int savedCents;
  final bool isDone;
  final DateTime createdAt;

  double get progress =>
      targetCents <= 0 ? 0 : (savedCents / targetCents).clamp(0.0, 1.0);

  int get remainingCents =>
      targetCents - savedCents < 0 ? 0 : targetCents - savedCents;

  SavingsGoal copyWith({
    String? name,
    int? targetCents,
    int? savedCents,
    bool? isDone,
  }) => SavingsGoal(
    id: id,
    name: name ?? this.name,
    targetCents: targetCents ?? this.targetCents,
    savedCents: savedCents ?? this.savedCents,
    isDone: isDone ?? this.isDone,
    createdAt: createdAt,
  );
}

class Debt {
  const Debt({
    required this.id,
    required this.person,
    required this.direction,
    required this.amountCents,
    required this.createdAt,
    this.note = '',
    this.dueDay,
    this.isSettled = false,
  });

  final String id;
  final String person;
  final DebtDirection direction;
  final int amountCents;
  final String note;
  final DateTime? dueDay;
  final bool isSettled;
  final DateTime createdAt;

  Debt copyWith({
    String? person,
    DebtDirection? direction,
    int? amountCents,
    String? note,
    DateTime? dueDay,
    bool? isSettled,
  }) => Debt(
    id: id,
    person: person ?? this.person,
    direction: direction ?? this.direction,
    amountCents: amountCents ?? this.amountCents,
    note: note ?? this.note,
    dueDay: dueDay ?? this.dueDay,
    isSettled: isSettled ?? this.isSettled,
    createdAt: createdAt,
  );
}
