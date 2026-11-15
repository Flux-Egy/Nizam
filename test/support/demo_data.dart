import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/time/day.dart';
import 'package:nizam/features/habits/data/drift_habit_repository.dart';
import 'package:nizam/features/habits/domain/habit.dart';
import 'package:nizam/features/gym/data/gym_repository.dart';
import 'package:nizam/features/gym/domain/workout.dart';
import 'package:nizam/features/health/data/health_repository.dart';
import 'package:nizam/features/health/domain/health.dart';
import 'package:nizam/features/prayer/data/drift_prayer_repository.dart';
import 'package:nizam/features/prayer/domain/prayer.dart';
import 'package:nizam/features/prayer/domain/prayer_times.dart';
import 'package:nizam/features/study/data/study_repository.dart';
import 'package:nizam/features/study/domain/study.dart';
import 'package:nizam/features/tasks/data/drift_task_repository.dart';
import 'package:nizam/features/tasks/domain/task.dart';

import 'test_database.dart';

// Wednesday 14 January 2026, 10:00.
final DateTime demoNow = DateTime(2026, 1, 14, 10);

/// The prayer-times location used by screenshots and theme tests.
const PrayerLocation demoLocation = PrayerLocation(
  name: 'القاهرة',
  latitude: 30.0444,
  longitude: 31.2357,
);
final DateTime _today = dateOnly(demoNow);

/// A database filled with believable sample data: a mix of tasks in every
/// state and habits with a few months of history.
Future<AppDatabase> createDemoDatabase() async {
  final db = createTestDatabase();
  final tasks = DriftTaskRepository(db, clock: () => demoNow);
  final habits = DriftHabitRepository(db, clock: () => demoNow);

  final demoTasks = [
    Task(
      id: 't1',
      title: 'حل واجب الفيزياء',
      dueAt: DateTime(2026, 1, 14, 17),
      hasDueTime: true,
      priority: TaskPriority.high,
      category: TaskCategory.study,
      isUrgent: true,
      isImportant: true,
      reminderMinutesBefore: 30,
      createdAt: demoNow,
      subtasks: const [
        Subtask(id: 's1', title: 'مسائل الباب التاني', isDone: true),
        Subtask(id: 's2', title: 'مراجعة القوانين'),
      ],
    ),
    Task(
      id: 't2',
      title: 'تمرين الجيم (Push)',
      dueAt: DateTime(2026, 1, 14, 19),
      hasDueTime: true,
      priority: TaskPriority.medium,
      category: TaskCategory.gym,
      isImportant: true,
      recurrence: RecurrenceType.weekly,
      createdAt: demoNow,
    ),
    Task(
      id: 't3',
      title: 'ترتيب الأوضة',
      dueAt: DateTime(2026, 1, 13),
      category: TaskCategory.home,
      isUrgent: true,
      createdAt: demoNow,
    ),
    Task(
      id: 't4',
      title: 'حفظ سورة الملك',
      dueAt: _today,
      priority: TaskPriority.low,
      category: TaskCategory.deen,
      isImportant: true,
      recurrence: RecurrenceType.daily,
      createdAt: demoNow,
    ),
    Task(
      id: 't5',
      title: 'مشروع البرمجة: صفحة تسجيل الدخول',
      dueAt: DateTime(2026, 1, 17),
      priority: TaskPriority.high,
      category: TaskCategory.study,
      isImportant: true,
      createdAt: demoNow,
    ),
    Task(
      id: 't6',
      title: 'امتحان شهر الرياضيات',
      dueAt: DateTime(2026, 1, 20, 9),
      hasDueTime: true,
      priority: TaskPriority.high,
      category: TaskCategory.study,
      isUrgent: true,
      isImportant: true,
      reminderMinutesBefore: 24 * 60,
      createdAt: demoNow,
    ),
    Task(id: 't7', title: 'أشتري كشكول جديد', createdAt: demoNow),
    Task(
      id: 't8',
      title: 'مراجعة كلمات الإنجليزي',
      dueAt: _today,
      category: TaskCategory.study,
      createdAt: demoNow,
    ),
  ];
  for (final (index, task) in demoTasks.indexed) {
    await tasks.save(task.copyWith(sortOrder: index));
  }
  await tasks.setCompleted('t8', DateTime(2026, 1, 14, 8));

  final start = addDays(_today, -80);
  final demoHabits = [
    Habit(
      id: 'h1',
      name: 'قراءة 10 صفحات',
      iconKey: 'book',
      colorValue: 0xFF00897B,
      startDay: start,
      createdAt: demoNow,
      reminderMinutes: 21 * 60,
    ),
    Habit(
      id: 'h2',
      name: 'الصحيان لصلاة الفجر',
      iconKey: 'sunrise',
      colorValue: 0xFFFFA000,
      startDay: start,
      createdAt: demoNow,
      sortOrder: 1,
    ),
    Habit(
      id: 'h3',
      name: 'تمرين',
      iconKey: 'dumbbell',
      colorValue: 0xFFE53935,
      frequency: HabitFrequency.timesPerWeek,
      timesPerWeek: 4,
      startDay: start,
      createdAt: demoNow,
      sortOrder: 2,
    ),
    Habit(
      id: 'h4',
      name: 'شرب 2 لتر مية',
      iconKey: 'water',
      colorValue: 0xFF1E88E5,
      startDay: start,
      createdAt: demoNow,
      sortOrder: 3,
    ),
    Habit(
      id: 'h5',
      name: 'السهر على الموبايل',
      iconKey: 'phone',
      colorValue: 0xFF546E7A,
      kind: HabitKind.bad,
      startDay: start,
      createdAt: demoNow,
      sortOrder: 4,
    ),
  ];
  for (final habit in demoHabits) {
    await habits.save(habit);
  }

  // A believable history: mostly done, with a few gaps.
  for (var back = 0; back <= 80; back++) {
    final day = addDays(_today, -back);
    if (back % 11 != 5 && back != 23) await habits.setLogged('h1', day, true);
    if (back != 0 && back % 6 != 2) await habits.setLogged('h2', day, true);
    if (back != 0 && day.weekday.isEven || back % 9 == 3) {
      await habits.setLogged('h3', day, true);
    }
    if (back != 0 && back % 4 != 1) await habits.setLogged('h4', day, true);
  }
  for (final back in [9, 31, 47, 52]) {
    await habits.setLogged('h5', addDays(_today, -back), true);
  }

  // A week of prayers: mostly on time, some in congregation, a few late or
  // missed. Today only Fajr has begun by 10:00.
  final prayers = DriftPrayerRepository(db, clock: () => demoNow);
  for (var back = 6; back >= 1; back--) {
    final day = addDays(_today, -back);
    for (final prayer in Prayer.values) {
      final status = switch ((back + prayer.index) % 9) {
        4 => PrayerStatus.late,
        7 when back > 3 => PrayerStatus.missed,
        _ => PrayerStatus.onTime,
      };
      await prayers.setRecord(
        day,
        prayer,
        PrayerRecord(
          status: status,
          inCongregation:
              status == PrayerStatus.onTime &&
              (prayer == Prayer.maghrib || prayer == Prayer.isha),
        ),
      );
    }
  }
  await prayers.setRecord(
    _today,
    Prayer.fajr,
    const PrayerRecord(status: PrayerStatus.onTime),
  );

  // Study: two subjects, a week of sessions and an exam.
  final study = StudyRepository(db, clock: () => demoNow);
  await study.saveSubject(
    Subject(
      id: 'math',
      name: 'رياضيات',
      colorValue: 0xFF1E88E5,
      weeklyGoalMinutes: 300,
      createdAt: demoNow,
    ),
  );
  await study.saveSubject(
    Subject(
      id: 'phys',
      name: 'فيزياء',
      colorValue: 0xFF8E24AA,
      weeklyGoalMinutes: 240,
      createdAt: demoNow,
      sortOrder: 1,
    ),
  );
  for (var back = 6; back >= 0; back--) {
    final day = addDays(_today, -back);
    await study.addSession(
      StudySession(
        id: 'ss$back',
        subjectId: back.isEven ? 'math' : 'phys',
        day: day,
        startedAt: day.add(const Duration(hours: 16)),
        minutes: 25 + back * 10,
      ),
    );
  }
  await study.saveExam(
    Exam(
      id: 'ex1',
      title: 'امتحان شهر الرياضيات',
      date: DateTime(2026, 1, 20),
      subjectId: 'math',
      createdAt: demoNow,
    ),
  );

  // Gym: two workouts this month.
  final gym = GymRepository(db, clock: () => demoNow);
  await gym.save(
    Workout(
      id: 'w1',
      day: addDays(_today, -2),
      name: 'Push',
      durationMinutes: 55,
      createdAt: demoNow,
      sets: const [
        WorkoutSet(exercise: 'Bench press', reps: 8, weightKg: 60),
        WorkoutSet(exercise: 'Bench press', reps: 6, weightKg: 65),
        WorkoutSet(exercise: 'Overhead press', reps: 8, weightKg: 35),
      ],
    ),
  );
  await gym.save(
    Workout(
      id: 'w2',
      day: addDays(_today, -4),
      name: 'Legs',
      durationMinutes: 60,
      createdAt: demoNow,
      sets: const [WorkoutSet(exercise: 'Squat', reps: 5, weightKg: 90)],
    ),
  );

  // A week of check-ins and today's breakfast.
  final health = HealthRepository(db, clock: () => demoNow);
  for (var back = 6; back >= 0; back--) {
    await health.saveDayLog(
      DayLog(
        day: addDays(_today, -back),
        waterGlasses: back == 0 ? 3 : 5 + back % 3,
        bedtimeMinutes: 23 * 60 + (back % 3) * 30,
        wakeMinutes: back == 0 ? 6 * 60 + 30 : 7 * 60,
        sleepQuality: 3 + back % 3,
        mood: 3 + back % 3,
        energy: 4,
      ),
    );
  }
  await health.addMeal(
    Meal(
      id: 'm1',
      day: _today,
      name: 'فول وبيض',
      type: MealType.breakfast,
      calories: 450,
      proteinGrams: 25,
      createdAt: demoNow,
    ),
  );
  return db;
}
