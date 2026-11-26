import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';

import '../support/test_app.dart';

void main() {
  testWidgets('start a 30-day challenge and tick today', (tester) async {
    await pumpNizamApp(tester, now: DateTime(2026, 1, 14, 22));
    await scrollPageTo(tester, HomeScreen, find.text('الإنجازات'));
    await tester.tap(find.text('الإنجازات'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-thirty-day')));
    await tester.pumpAndSettle();
    expect(find.text('اختار تحدي 30 يوم'), findsOneWidget);
    await tester.tap(find.byKey(const Key('new-thirty-day')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('preset-quran')));
    await tester.pumpAndSettle();
    expect(find.text('صفحة قرآن كل يوم'), findsOneWidget);
    expect(find.textContaining('0 من 30'), findsOneWidget);
    await tester.tap(find.text('عملتها النهارده'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 من 30'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await goBack(tester);
    await goBack(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
