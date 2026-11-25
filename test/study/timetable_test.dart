import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/study/data/timetable_repository.dart';

void main() {
  late AppDatabase db;
  late TimetableRepository timetable;
  late NotesRepository notes;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    timetable = TimetableRepository(db);
    notes = NotesRepository(db);
  });

  tearDown(() => db.close());

  group('TimetableRepository', () {
    test('creates, sorts and soft-deletes entries', () async {
      await timetable.createEntry(
        title: 'Maths',
        weekday: DateTime.monday,
        startMinutes: 10 * 60,
        endMinutes: 11 * 60,
      );
      await timetable.createEntry(
        title: 'Physics',
        weekday: DateTime.monday,
        startMinutes: 8 * 60,
        endMinutes: 9 * 60,
      );
      await timetable.createEntry(
        title: 'Chemistry',
        weekday: DateTime.wednesday,
        startMinutes: 9 * 60,
        endMinutes: 10 * 60,
      );
      var entries = await timetable.watchEntries().first;
      expect(entries.map((e) => e.title), ['Physics', 'Maths', 'Chemistry']);

      await timetable.deleteEntry(entries[0].id);
      entries = await timetable.watchEntries().first;
      expect(entries.map((e) => e.title), ['Maths', 'Chemistry']);
    });

    test('upsert keeps id and updates fields', () async {
      final e = await timetable.createEntry(
        title: 'Maths',
        weekday: DateTime.monday,
        startMinutes: 10 * 60,
        endMinutes: 11 * 60,
      );
      await timetable.upsertEntry(
        e.copyWith(location: 'Hall B', reminderMinutesBefore: 30),
      );
      final entries = await timetable.watchEntries().first;
      expect(entries.single.location, 'Hall B');
      expect(entries.single.reminderMinutesBefore, 30);
    });
  });

  group('NotesRepository', () {
    test('creates, updates and soft-deletes notes', () async {
      final n = await notes.createNote(title: 'Derivatives', body: 'rules');
      await notes.createNote(title: 'Integrals');

      await notes.upsertNote(n.copyWith(body: 'chain rule too'));
      var all = await notes.watchNotes().first;
      expect(all.length, 2);
      expect(all.firstWhere((x) => x.id == n.id).body, 'chain rule too');

      await notes.deleteNote(n.id);
      all = await notes.watchNotes().first;
      expect(all.single.title, 'Integrals');
    });
  });
}
