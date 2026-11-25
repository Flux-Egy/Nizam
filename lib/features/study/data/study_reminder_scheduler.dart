import '../../../core/notifications/notification_gateway.dart';
import '../../../core/time/day.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/study.dart';
import '../domain/timetable.dart';

/// Reminders for the weekly timetable and upcoming exams.
///
/// A timetable entry gets a weekly repeat [TimetableEntry.reminderMinutesBefore]
/// minutes before the class. Every upcoming exam also gets three one-off
/// "revision plan" nudges: a week before, three days before and the day
/// before, so revision never sneaks up on you.
///
/// Both groups are rebuilt wholesale on the daily resync (and whenever the
/// user edits an entry or an exam), keyed off the payload prefixes so they
/// never collide with the focus-timer notifications.
class StudyReminderScheduler {
  StudyReminderScheduler(this._gateway, {required this._l10n});

  /// Tapping a class reminder opens the timetable.
  static const String timetablePayload = '/home/study/timetable';

  /// Tapping an exam reminder opens the study screen.
  static const String examPayload = '/home/study?from=exam';

  /// Days before the exam when a revision nudge fires, at 18:00.
  static const List<int> examNudgeDaysBefore = [7, 3, 1];

  final NotificationGateway _gateway;
  final AppLocalizations Function() _l10n;

  Future<void> resyncTimetable(
    List<TimetableEntry> entries,
    DateTime now,
  ) async {
    final l10n = _l10n();
    await _gateway.cancelByPayloadPrefix(timetablePayload);
    for (final e in entries) {
      if (e.reminderMinutesBefore <= 0) continue;
      await _gateway.scheduleWeekly(
        id: stableNotificationId('timetable/${e.id}'),
        channel: NotificationChannel.study,
        title: l10n.timetableReminderTitle(e.title),
        weekday: e.weekday,
        minutesOfDay: e.startMinutes - e.reminderMinutesBefore,
        payload: timetablePayload,
        body: l10n.timetableReminderBody(e.reminderMinutesBefore),
      );
    }
  }

  Future<void> resyncExams(List<Exam> exams, DateTime now) async {
    final l10n = _l10n();
    await _gateway.cancelByPayloadPrefix(examPayload);
    final today = dateOnly(now);
    for (final exam in exams) {
      final daysLeft = daysBetween(today, dateOnly(exam.date));
      for (final before in examNudgeDaysBefore) {
        if (daysLeft < before) continue;
        final day = dateOnly(exam.date).subtract(Duration(days: before));
        await _gateway.scheduleOnce(
          id: stableNotificationId('exam/${exam.id}/$before'),
          channel: NotificationChannel.study,
          title: l10n.examReminderTitle(exam.title),
          when: DateTime(day.year, day.month, day.day, 18),
          payload: examPayload,
          body: l10n.examReminderBody(before),
        );
      }
    }
  }
}
