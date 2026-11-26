import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/features/diary/data/diary_repository.dart';
import 'package:nizam/features/diary/domain/diary.dart';
import 'package:nizam/features/diary/domain/diary_templates.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_app.dart';
import '../support/test_database.dart';

void main() {
  final now = DateTime(2026, 1, 14, 22);

  test('the PIN is stored only as a salted hash', () {
    final a = PinHasher.hash('1234', 'salt-a');
    expect(a, isNot(contains('1234')));
    expect(PinHasher.hash('1234', 'salt-a'), a);
    expect(PinHasher.hash('1234', 'salt-b'), isNot(a));
    expect(PinHasher.isValidPin('12'), isFalse);
    expect(PinHasher.isValidPin('1234'), isTrue);
  });

  test('entries: pinned first, then newest', () async {
    final AppDatabase db = createTestDatabase();
    addTearDown(db.close);
    final repo = DiaryRepository(db, clock: () => now);
    DiaryEntry entry(String id, int day, {bool pinned = false}) => DiaryEntry(
      id: id,
      day: DateTime(2026, 1, day),
      body: 'Entry $id',
      pinned: pinned,
      createdAt: now,
      updatedAt: now,
    );
    await repo.save(entry('old', 10, pinned: true));
    await repo.save(entry('new', 14));
    await repo.save(entry('mid', 12));
    expect((await repo.watchEntries().first).map((e) => e.id), [
      'old',
      'new',
      'mid',
    ]);
    await repo.delete('new');
    expect(await repo.watchEntries().first, hasLength(2));
  });

  testWidgets('write an entry, lock with a PIN, unlock', (tester) async {
    final app = await pumpNizamApp(tester, now: now);
    await scrollPageTo(tester, HomeScreen, find.text('اليوميات'));
    await tester.tap(find.text('اليوميات'));
    await tester.pumpAndSettle();
    expect(find.text('مساحتك الخاصة'), findsOneWidget);

    // Write and go back: it saves itself.
    await tester.tap(find.text('اكتب'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'يوم حلو الحمد لله');
    await goBack(tester);
    expect(find.text('يوم حلو الحمد لله'), findsOneWidget);
    final rows = await app.db.select(app.db.diaryEntries).get();
    expect(rows.single.body, 'يوم حلو الحمد لله');

    // Set a PIN (twice), lock, and open again.
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اقفل برقم سري'));
    await tester.pumpAndSettle();
    for (var round = 0; round < 2; round++) {
      for (final d in ['1', '2', '3', '4']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('diary_pin_hash'), isNot(contains('1234')));

    await tester.tap(find.byTooltip('اقفل دلوقتي'));
    await tester.pumpAndSettle();
    expect(find.text('اليوميات مقفولة'), findsOneWidget);
    expect(find.text('يوم حلو الحمد لله'), findsNothing);

    // A wrong PIN keeps it shut; the right one opens it.
    for (final d in ['9', '9', '9', '9']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('اليوميات مقفولة'), findsOneWidget);
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('يوم حلو الحمد لله'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  test('a template puts each prompt on its own line with room to answer', () {
    const t = DiaryTemplate(title: 'T', prompts: ['A?', 'B?']);
    expect(t.body, 'A?\n\nB?');
  });

  testWidgets('a quick-questions template fills the new entry', (tester) async {
    await pumpNizamApp(tester, now: now);
    await scrollPageTo(tester, HomeScreen, find.text('اليوميات'));
    await tester.tap(find.text('اليوميات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اكتب'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('diary-template-أسئلة سريعة')));
    await tester.pumpAndSettle();
    expect(find.textContaining('يومي كان عامل إزاي'), findsOneWidget);
    await goBack(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
