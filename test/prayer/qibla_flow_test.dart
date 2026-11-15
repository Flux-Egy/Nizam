import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/platform/system_compass.dart';
import 'package:nizam/features/prayer/domain/prayer_times.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

import '../support/test_app.dart';

void main() {
  final now = DateTime(2026, 1, 14, 10);
  const cairo = PrayerLocation(
    name: 'القاهرة',
    latitude: 30.0444,
    longitude: 31.2357,
  );

  Future<(TestApp, StreamController<CompassReading>)> openQibla(
    WidgetTester tester,
  ) async {
    final compass = StreamController<CompassReading>.broadcast();
    addTearDown(compass.close);
    final app = await pumpNizamApp(
      tester,
      now: now,
      settings: const AppSettings(prayerLocation: cairo),
      overrides: [
        compassSourceProvider.overrideWithValue((_, _) => compass.stream),
      ],
    );
    await tester.tap(find.text('العبادات'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('اتجاه القبلة'));
    await tester.pumpAndSettle();
    // Cairo → 136°.
    expect(find.text('136° من الشمال'), findsOneWidget);
    await tester.tap(find.text('اتجاه القبلة'));
    await tester.pumpAndSettle();
    return (app, compass);
  }

  testWidgets('tells which way to turn', (tester) async {
    final (app, compass) = await openQibla(tester);
    expect(find.text('حط الموبايل مفرود قدامك…'), findsOneWidget);

    compass.add(const CompassReading(heading: 100, accuracy: 3));
    await tester.pumpAndSettle();
    expect(find.text('لف يمين 36°'), findsOneWidget);
    expect(find.textContaining('كم من القاهرة'), findsOneWidget);

    await disposeNizamApp(tester, app);
  });

  testWidgets('says when the phone faces the Qibla', (tester) async {
    final (app, compass) = await openQibla(tester);
    compass.add(const CompassReading(heading: 138, accuracy: 1));
    await tester.pumpAndSettle();
    expect(find.text('إنت متجه للقبلة ✓'), findsOneWidget);
    // Low accuracy asks for calibration.
    expect(find.textContaining('معايرة'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });

  testWidgets('falls back to the angle without a compass', (tester) async {
    final (app, compass) = await openQibla(tester);
    compass.addError(PlatformException(code: 'no_sensor'));
    await tester.pumpAndSettle();
    expect(find.textContaining('مفيهوش بوصلة'), findsOneWidget);
    expect(find.text('136° من الشمال'), findsOneWidget);
    await disposeNizamApp(tester, app);
  });
}
