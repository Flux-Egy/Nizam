// Renders the recovery section for a visual check:
//
//   flutter test tool/recovery_shots_test.dart --update-goldens
//
// The images land in docs/screenshots/ at 360 x 800 dp.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/app.dart';
import 'package:nizam/core/database/app_database.dart';
import 'package:nizam/core/theme/theme_options.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';
import 'package:nizam/features/recovery/presentation/recovery_screen.dart';
import 'package:nizam/features/recovery/data/recovery_repository.dart';
import 'package:nizam/features/recovery/domain/recovery.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

import '../test/support/demo_data.dart';
import '../test/support/test_app.dart';

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(NizamApp),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );
}

Future<void> _seed(AppDatabase db) async {
  final repo = RecoveryRepository(db, clock: () => demoNow);
  await repo.ensureBuiltinActions();
  await repo.addPlanItem(
    RecoveryPlanKind.reason,
    'عشان مش عايز أرجع أحس بالذنب بعدها',
  );
  await repo.addPlanItem(
    RecoveryPlanKind.reason,
    'عشان وقتي بيروح وأنا مش حاسس',
  );
  // A week of urges, mostly late at night, one slip eight days ago.
  final urges = <(int day, int hour, RecoveryTrigger, RecoveryOutcome?)>[
    (6, 23, RecoveryTrigger.lateNight, RecoveryOutcome.passed),
    (7, 0, RecoveryTrigger.phoneInBed, RecoveryOutcome.passed),
    (8, 23, RecoveryTrigger.bored, RecoveryOutcome.passed),
    (9, 23, RecoveryTrigger.lateNight, RecoveryOutcome.slipped),
    (11, 1, RecoveryTrigger.phoneInBed, RecoveryOutcome.passed),
    (12, 22, RecoveryTrigger.stressed, RecoveryOutcome.passed),
    (13, 23, RecoveryTrigger.lateNight, RecoveryOutcome.passed),
    (13, 23, RecoveryTrigger.socialMedia, RecoveryOutcome.passed),
  ];
  for (var i = 0; i < urges.length; i++) {
    final (day, hour, trigger, outcome) = urges[i];
    final at = DateTime(2026, 1, day, hour, 12 + i);
    final event = RecoveryEvent(
      id: 'seed-$i',
      kind: RecoveryEventKind.urge,
      at: at,
      trigger: trigger,
      outcome: outcome,
    );
    // The repository clock is fixed, so write through the public API with a
    // clock that reports the seed's own time.
    final seeded = RecoveryRepository(
      db,
      clock: () => at,
      newId: () => 'seed-$i',
    );
    await seeded.startUrge(trigger: trigger);
    if (outcome != null) {
      await seeded.closeUrge(event.id, outcome: outcome);
    }
  }
  final slipRepo = RecoveryRepository(
    db,
    clock: () => DateTime(2026, 1, 9, 23, 40),
    newId: () => 'seed-slip',
  );
  await slipRepo.logSlip(trigger: RecoveryTrigger.lateNight);
  await repo.setStepDone('step_grayscale', true);
  await repo.setStepDone('step_phone_out', true);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('recovery screens', (tester) async {
    // Shadows off (the test default) paints a floating button's shadow as a
    // solid black ring, which is not what the phone shows. Turn them on
    // before the first frame is painted.
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    final db = await createDemoDatabase();
    await _seed(db);

    final app = await pumpNizamApp(
      tester,
      now: demoNow,
      database: db,
      settings: AppSettings(
        displayName: 'عمر',
        prayerLocation: demoLocation,
        themeStyle: AppThemeStyle.classicLight,
      ),
    );

    await scrollPageTo(tester, HomeScreen, find.text('الإقلاع'));
    await tester.tap(find.text('الإقلاع'));
    await tester.pumpAndSettle();
    await _shot(tester, 'recovery_hub');

    await tester.tap(find.text('عندي رغبة دلوقتي'));
    await tester.pumpAndSettle();
    await _shot(tester, 'recovery_urge_triggers');

    await tester.tap(find.text('ملل'));
    await tester.pumpAndSettle();
    await _shot(tester, 'recovery_breathe');

    await tester.tap(find.text('خلصت'));
    await tester.pumpAndSettle();
    await _shot(tester, 'recovery_actions');

    await tester.tap(find.text('كوباية مية ساقعة'));
    await tester.pumpAndSettle();
    await _shot(tester, 'recovery_outcome');

    await tester.tap(find.text('وقعت'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('السجل'));
    await tester.pumpAndSettle();
    await _shot(tester, 'recovery_history');
    await goBack(tester);

    await scrollPageTo(tester, RecoveryScreen, find.text('قلل الوصول'));
    await tester.tap(find.text('قلل الوصول'));
    await tester.pumpAndSettle();
    await _shot(tester, 'recovery_friction');

    await disposeNizamApp(tester, app);
  });
}
