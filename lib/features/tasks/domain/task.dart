import '../../../core/time/day.dart';

/// How pressing a task is. Used for sorting and for the coloured checkbox.
enum TaskPriority { none, low, medium, high }

/// The fixed life areas a task can belong to.
enum TaskCategory { study, gym, home, personal, deen }

/// How a task repeats after it is completed.
enum RecurrenceType {
  none,

  /// Every day.
  daily,

  /// On the weekdays listed in [Task.recurrenceWeekdays].
  weekdays,

  /// Same weekday every week.
  weekly,

  /// Same day-of-month every month.
  monthly,
}

/// The four quadrants of the Eisenhower matrix.
enum Quadrant {
  /// Urgent and important – do it now.
  doNow(urgent: true, important: true),

  /// Important, not urgent – schedule it.
  schedule(urgent: false, important: true),

  /// Urgent, not important – get it out of the way quickly.
  quick(urgent: true, important: false),

  /// Neither – leave it for later (or drop it).
  later(urgent: false, important: false);

  const Quadrant({required this.urgent, required this.important});

  final bool urgent;
  final bool important;
}

/// A step inside a [Task].
class Subtask {
  const Subtask({
    required this.id,
    required this.title,
    this.isDone = false,
    this.sortOrder = 0,
  });

  final String id;
  final String title;
  final bool isDone;
  final int sortOrder;

  Subtask copyWith({String? title, bool? isDone, int? sortOrder}) => Subtask(
    id: id,
    title: title ?? this.title,
    isDone: isDone ?? this.isDone,
    sortOrder: sortOrder ?? this.sortOrder,
  );
}

/// Marker used by [Task.copyWith] to tell "leave unchanged" apart from
/// "set to null" for nullable fields.
const Object _unset = Object();

/// A to-do item.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.createdAt,
    this.notes = '',
    this.dueAt,
    this.hasDueTime = false,
    this.priority = TaskPriority.none,
    this.category = TaskCategory.personal,
    this.isUrgent = false,
    this.isImportant = false,
    this.recurrence = RecurrenceType.none,
    this.recurrenceWeekdays = const {},
    this.reminderMinutesBefore,
    this.completedAt,
    this.sortOrder = 0,
    this.subtasks = const [],
    this.topOnDay,
    this.deferredOnDay,
  });

  final String id;
  final String title;
  final String notes;

  /// Local due date. When [hasDueTime] is false only the date part matters.
  final DateTime? dueAt;
  final bool hasDueTime;

  final TaskPriority priority;
  final TaskCategory category;

  /// Eisenhower flags.
  final bool isUrgent;
  final bool isImportant;

  final RecurrenceType recurrence;

  /// Weekdays (Monday = 1 … Sunday = 7) used by [RecurrenceType.weekdays].
  final Set<int> recurrenceWeekdays;

  /// Minutes before the due moment to fire a reminder; `null` = no reminder.
  final int? reminderMinutesBefore;

  /// The day (date only) this task is one of the top three; null otherwise.
  /// Daily by design: tomorrow starts with a clean slate.
  final DateTime? topOnDay;

  /// The day (date only) this task was marked "not today"; it stays off
  /// today's list for that day only.
  final DateTime? deferredOnDay;

  /// When the task was ticked off; `null` while it is still open.
  final DateTime? completedAt;

  /// Manual position in lists (drag to reorder). Lower comes first.
  final int sortOrder;

  final DateTime createdAt;
  final List<Subtask> subtasks;

  bool get isCompleted => completedAt != null;
  bool get isRecurring => recurrence != RecurrenceType.none;

  /// The due date without its time, or `null` when the task has no date.
  DateTime? get dueDay => dueAt == null ? null : dateOnly(dueAt!);

  Quadrant get quadrant => Quadrant.values.firstWhere(
    (q) => q.urgent == isUrgent && q.important == isImportant,
  );

  int get doneSubtasks => subtasks.where((s) => s.isDone).length;

  /// The moment this task is actually due.
  ///
  /// A date-only task is considered due at the end of its day, so it only
  /// becomes overdue once the day is over.
  DateTime? get dueMoment {
    final due = dueAt;
    if (due == null) return null;
    return hasDueTime ? due : addDays(dateOnly(due), 1);
  }

  bool isOverdue(DateTime now) {
    final moment = dueMoment;
    return !isCompleted && moment != null && moment.isBefore(now);
  }

  bool isDueOn(DateTime day) => dueAt != null && isSameDay(dueAt!, day);

  /// When the reminder notification should fire, or `null` if there is none.
  ///
  /// Date-only tasks are reminded relative to 9:00 in the morning.
  DateTime? get reminderAt {
    final due = dueAt;
    final minutes = reminderMinutesBefore;
    if (due == null || minutes == null) return null;
    final base = hasDueTime ? due : DateTime(due.year, due.month, due.day, 9);
    return base.subtract(Duration(minutes: minutes));
  }

  Task copyWith({
    String? id,
    String? title,
    String? notes,
    Object? dueAt = _unset,
    bool? hasDueTime,
    TaskPriority? priority,
    TaskCategory? category,
    bool? isUrgent,
    bool? isImportant,
    RecurrenceType? recurrence,
    Set<int>? recurrenceWeekdays,
    Object? reminderMinutesBefore = _unset,
    Object? completedAt = _unset,
    int? sortOrder,
    DateTime? createdAt,
    List<Subtask>? subtasks,
    Object? topOnDay = _unset,
    Object? deferredOnDay = _unset,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    dueAt: identical(dueAt, _unset) ? this.dueAt : dueAt as DateTime?,
    hasDueTime: hasDueTime ?? this.hasDueTime,
    priority: priority ?? this.priority,
    category: category ?? this.category,
    isUrgent: isUrgent ?? this.isUrgent,
    isImportant: isImportant ?? this.isImportant,
    recurrence: recurrence ?? this.recurrence,
    recurrenceWeekdays: recurrenceWeekdays ?? this.recurrenceWeekdays,
    reminderMinutesBefore: identical(reminderMinutesBefore, _unset)
        ? this.reminderMinutesBefore
        : reminderMinutesBefore as int?,
    completedAt: identical(completedAt, _unset)
        ? this.completedAt
        : completedAt as DateTime?,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    subtasks: subtasks ?? this.subtasks,
    topOnDay: identical(topOnDay, _unset)
        ? this.topOnDay
        : topOnDay as DateTime?,
    deferredOnDay: identical(deferredOnDay, _unset)
        ? this.deferredOnDay
        : deferredOnDay as DateTime?,
  );
}

/// True when [day] is this task's top-three day.
bool isTopOn(Task task, DateTime day) =>
    task.topOnDay != null && dayKey(task.topOnDay!) == dayKey(day);

/// True when this task is deferred for [day].
bool isDeferredOn(Task task, DateTime day) =>
    task.deferredOnDay != null && dayKey(task.deferredOnDay!) == dayKey(day);
