import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizam/features/settings/presentation/backup_password.dart';
import 'package:nizam/l10n/app_localizations.dart';

/// A page with one button that opens the dialog and records what it returns.
Future<void> _pump(
  WidgetTester tester, {
  required Future<String?> Function(BuildContext) open,
  required void Function(String?) onResult,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => onResult(await open(context)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new password has to be long enough', (tester) async {
    await _pump(
      tester,
      open: askNewBackupPassword,
      onResult: (_) => fail('the dialog should not close'),
    );

    await tester.enterText(find.byKey(const Key('backup-password')), 'short');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('كلمة السر 8 حروف على الأقل'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('a new password is typed twice', (tester) async {
    await _pump(
      tester,
      open: askNewBackupPassword,
      onResult: (_) => fail('the dialog should not close'),
    );

    await tester.enterText(
      find.byKey(const Key('backup-password')),
      'long-enough-1',
    );
    await tester.enterText(
      find.byKey(const Key('backup-password-confirm')),
      'long-enough-2',
    );
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('الكلمتين مش زي بعض'), findsOneWidget);
  });

  testWidgets('a matching password comes back to the caller', (tester) async {
    String? result;
    await _pump(
      tester,
      open: askNewBackupPassword,
      onResult: (value) => result = value,
    );

    await tester.enterText(
      find.byKey(const Key('backup-password')),
      'long-enough-1',
    );
    await tester.enterText(
      find.byKey(const Key('backup-password-confirm')),
      'long-enough-1',
    );
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(result, 'long-enough-1');
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('a wrong restore password is answered in the same dialog', (
    tester,
  ) async {
    await _pump(
      tester,
      open: (context) => askBackupPassword(context, error: 'كلمة السر غلط، جرّب تاني'),
      onResult: (_) => fail('the dialog should not close'),
    );

    expect(find.text('كلمة السر غلط، جرّب تاني'), findsOneWidget);
    expect(find.byKey(const Key('backup-password-confirm')), findsNothing);
  });
}
