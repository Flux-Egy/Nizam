/// One recurring class or section in the weekly timetable.
class TimetableEntry {
  const TimetableEntry({
    required this.id,
    required this.title,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    required this.createdAt,
    this.subjectId,
    this.location = '',
    this.reminderMinutesBefore = 10,
  });

  final String id;

  /// Optional link to a study subject.
  final String? subjectId;
  final String title;

  /// Monday = 1 … Sunday = 7.
  final int weekday;

  /// Minutes after midnight.
  final int startMinutes;
  final int endMinutes;
  final String location;

  /// Reminder this long before the class; 0 = no reminder.
  final int reminderMinutesBefore;
  final DateTime createdAt;

  TimetableEntry copyWith({
    String? title,
    String? subjectId,
    int? weekday,
    int? startMinutes,
    int? endMinutes,
    String? location,
    int? reminderMinutesBefore,
  }) => TimetableEntry(
    id: id,
    title: title ?? this.title,
    subjectId: subjectId ?? this.subjectId,
    weekday: weekday ?? this.weekday,
    startMinutes: startMinutes ?? this.startMinutes,
    endMinutes: endMinutes ?? this.endMinutes,
    location: location ?? this.location,
    reminderMinutesBefore: reminderMinutesBefore ?? this.reminderMinutesBefore,
    createdAt: createdAt,
  );
}

/// A quick note attached to a subject (the "lesson bank").
class SubjectNote {
  const SubjectNote({
    required this.id,
    required this.title,
    required this.createdAt,
    this.subjectId,
    this.body = '',
  });

  final String id;
  final String? subjectId;
  final String title;
  final String body;
  final DateTime createdAt;

  SubjectNote copyWith({String? title, String? body, String? subjectId}) =>
      SubjectNote(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        subjectId: subjectId ?? this.subjectId,
        createdAt: createdAt,
      );
}
