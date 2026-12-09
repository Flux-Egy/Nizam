import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/notifications/notification_gateway.dart';
import 'package:nizam/features/settings/presentation/settings_screen.dart';

import '../support/fake_notification_gateway.dart';
import '../support/test_app.dart';

/// A gateway the phone refuses: it reports a failure for one channel, the way
/// the real service does when Android turns an alarm down.
class RefusingGateway extends FakeNotificationGateway
    implements ReminderFailureReporter {
  RefusingGateway(this._failures);

  final ValueNotifier<Map<NotificationChannel, ReminderFailure>> _failures;

  /// How many times the app asked the phone what it already holds. Every
  /// rebuild of the reminders starts here, so a retry moves this number.
  int resyncCalls = 0;

  @override
  ValueListenable<Map<NotificationChannel, ReminderFailure>> get failures =>
      _failures;

  @override
  Future<Set<int>> pendingIds(String payload) {
    resyncCalls++;
    return super.pendingIds(payload);
  }
}

const _title = 'تذكيرات مش متسجلة';
const _retry = 'جرّب تاني';

void main() {
  testWidgets('a refused reminder is named, and can be retried', (tester) async {
    final failures =
        ValueNotifier<Map<NotificationChannel, ReminderFailure>>({
          NotificationChannel.prayers: ReminderFailure(
            channel: NotificationChannel.prayers,
            at: DateTime(2026, 12, 9, 22),
            detail: 'exact_alarms_not_permitted',
          ),
        });
    addTearDown(failures.dispose);
    final gateway = RefusingGateway(failures);

    final app = await pumpNizamApp(
      tester,
      now: DateTime(2026, 12, 9, 22),
      gateway: gateway,
    );
    await openSettings(tester);
    await scrollPageTo(tester, SettingsScreen, find.text(_title));

    expect(find.text(_title), findsOneWidget);
    // The channel is named in the user's words, not the platform's error code.
    expect(find.textContaining('الصلاة'), findsWidgets);
    expect(find.textContaining('exact_alarms_not_permitted'), findsNothing);

    final before = gateway.resyncCalls;
    await tester.tap(find.text(_retry));
    await tester.pumpAndSettle();
    expect(gateway.resyncCalls, greaterThan(before));

    // The phone takes them this time: the card has nothing left to say.
    failures.value = {};
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);

    await disposeNizamApp(tester, app);
  });

  testWidgets('nothing is shown while every reminder was accepted', (
    tester,
  ) async {
    final failures =
        ValueNotifier<Map<NotificationChannel, ReminderFailure>>({});
    addTearDown(failures.dispose);

    final app = await pumpNizamApp(
      tester,
      now: DateTime(2026, 12, 9, 22),
      gateway: RefusingGateway(failures),
    );
    await openSettings(tester);

    expect(find.text(_title), findsNothing);
    expect(find.text(_retry), findsNothing);

    await disposeNizamApp(tester, app);
  });
}
