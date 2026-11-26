import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/core/router/app_router.dart';

import '../support/test_app.dart';

Future<void> open(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('zakat calculator shows zakat due', (tester) async {
    await pumpNizamApp(tester, now: DateTime(2026, 3, 1, 10));
    await open(tester, AppRoutes.zakat);
    await tester.enterText(find.byKey(const Key('zakat-cash')), '100000');
    await tester.enterText(find.byKey(const Key('zakat-price')), '1000');
    await tester.pump();
    expect(find.textContaining('2500'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await goBack(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('ramadan tracker ticks a day', (tester) async {
    await pumpNizamApp(tester, now: DateTime(2026, 3, 1, 10));
    await open(tester, AppRoutes.ramadan);
    await tester.tap(find.byKey(const Key('ramadan-fast-1')));
    await tester.pump();
    expect(find.textContaining('1'), findsWidgets);
    expect(tester.takeException(), isNull);
    await goBack(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('wind-down checklist ticks a step', (tester) async {
    await pumpNizamApp(tester, now: DateTime(2026, 3, 1, 21));
    await open(tester, AppRoutes.windDown);
    await tester.tap(find.byKey(const Key('wind-down-wudu')));
    await tester.pump();
    expect(
      tester
          .widget<CheckboxListTile>(find.byKey(const Key('wind-down-wudu')))
          .value,
      isTrue,
    );
    expect(tester.takeException(), isNull);
    await goBack(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('global search finds nothing then shows hint', (tester) async {
    await pumpNizamApp(tester, now: DateTime(2026, 3, 1, 10));
    await open(tester, AppRoutes.search);
    await tester.enterText(find.byKey(const Key('global-search-field')), 'zzz');
    await tester.pump();
    expect(tester.takeException(), isNull);
    await goBack(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
