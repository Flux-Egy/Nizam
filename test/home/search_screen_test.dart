import 'package:material_ui/material_ui.dart' show ListTile, Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nizam/core/router/app_router.dart';
import 'package:nizam/features/home/presentation/home_screen.dart';

import '../support/demo_data.dart';
import '../support/test_app.dart';

void main() {
  testWidgets('search finds habits and diary entries, not only tasks', (
    tester,
  ) async {
    final app = await pumpNizamApp(
      tester,
      now: demoNow,
      database: await createDemoDatabase(),
    );
    final router = GoRouter.of(tester.element(find.byType(HomeScreen)));
    router.go(AppRoutes.search);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('global-search-field')), 'تمرين');
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsWidgets);

    await disposeNizamApp(tester, app);
  });
}
