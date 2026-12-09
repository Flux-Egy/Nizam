// Renders the two new settings pieces for a visual check:
//
//   flutter test tool/settings_shots_test.dart --update-goldens
//
// The images land in docs/screenshots/ at 360 x 800 dp.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/app.dart';
import 'package:nizam/core/notifications/notification_gateway.dart';
import 'package:nizam/core/theme/theme_options.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';
import 'package:nizam/features/settings/presentation/settings_screen.dart';

import '../test/support/demo_data.dart';
import '../test/support/fake_notification_gateway.dart';
import '../test/support/test_app.dart';

/// A phone that turned the prayer alarms down.
class _RefusingGateway extends FakeNotificationGateway
    implements ReminderFailureReporter {
  final ValueNotifier<Map<NotificationChannel, ReminderFailure>> _failures =
      ValueNotifier(const {});

  @override
  ValueListenable<Map<NotificationChannel, ReminderFailure>> get failures =>
      _failures;

  void refuse(NotificationChannel channel) {
    _failures.value = {
      channel: ReminderFailure(
        channel: channel,
        at: demoNow,
        detail: 'exact_alarms_not_permitted',
      ),
    };
  }
}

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

void main() {
  setUpAll(loadAppFonts);

  testWidgets('settings additions', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);

    final gateway = _RefusingGateway()..refuse(NotificationChannel.prayers);
    final app = await pumpNizamApp(
      tester,
      now: demoNow,
      database: await createDemoDatabase(),
      gateway: gateway,
      settings: const AppSettings(
        displayName: 'عمر',
        themeStyle: AppThemeStyle.classicLight,
      ),
    );

    await openSettings(tester);
    await scrollPageTo(tester, SettingsScreen, find.text('نسخة محمية بكلمة سر'));
    await _shot(tester, 'settings_backup_rows');

    await tester.tap(find.text('نسخة محمية بكلمة سر'));
    await tester.pumpAndSettle();
    await _shot(tester, 'backup_password_dialog');

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    await scrollPageTo(tester, SettingsScreen, find.text('تذكيرات مش متسجلة'));
    await _shot(tester, 'settings_reminder_health');

    await disposeNizamApp(tester, app);
  });
}
