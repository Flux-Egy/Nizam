/// A school or university subject the user studies.
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.weeklyGoalMinutes = 0,
    this.isArchived = false,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final int colorValue;

  /// Minutes a week the user wants to study it; 0 = no goal.
  final int weeklyGoalMinutes;
  final bool isArchived;
  final int sortOrder;
  final DateTime createdAt;

  Subject copyWith({
    String? name,
    int? colorValue,
    int? weeklyGoalMinutes,
    bool? isArchived,
    int? sortOrder,
  }) => Subject(
    id: id,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    weeklyGoalMinutes: weeklyGoalMinutes ?? this.weeklyGoalMinutes,
    isArchived: isArchived ?? this.isArchived,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt,
  );
}

/// Time spent studying one subject.
class StudySession {
  const StudySession({
    required this.id,
    required this.subjectId,
    required this.day,
    required this.startedAt,
    required this.minutes,
    this.note = '',
  });

  final String id;
  final String subjectId;
  final DateTime day;
  final DateTime startedAt;
  final int minutes;
  final String note;
}

/// An upcoming exam, counted down on the study screen.
class Exam {
  const Exam({
    required this.id,
    required this.title,
    required this.date,
    required this.createdAt,
    this.subjectId,
  });

  final String id;
  final String title;
  final DateTime date;
  final String? subjectId;
  final DateTime createdAt;
}
