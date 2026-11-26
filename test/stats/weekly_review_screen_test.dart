import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';

import '../support/test_app.dart';

void main() {
  testWidgets('the weekly review opens from Stats and shows the mood year', (
    tester,
  ) async {
    await pumpNizamApp(tester, now: DateTime(2026, 1, 14, 22));
    await scrollPageTo(tester, HomeScreen, find.text('الإحصائيات'));
    await tester.tap(find.text('الإحصائيات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-weekly-review')));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'المراجعة الأسبوعية'), findsOneWidget);
    expect(find.text('آخر 7 أيام'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await goBack(tester);
    await goBack(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
