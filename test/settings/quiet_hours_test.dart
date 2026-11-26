import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/features/settings/domain/app_settings.dart';

void main() {
  test('quiet hours are off by default', () {
    expect(const AppSettings().isQuietAt(2 * 60), isFalse);
  });

  test('a window that wraps past midnight covers late night and early morning',
      () {
    const s = AppSettings(
      quietHours: true,
      quietStartMinutes: 23 * 60,
      quietEndMinutes: 6 * 60,
    );
    expect(s.isQuietAt(23 * 60), isTrue);
    expect(s.isQuietAt(0), isTrue);
    expect(s.isQuietAt(5 * 60 + 59), isTrue);
    expect(s.isQuietAt(6 * 60), isFalse);
    expect(s.isQuietAt(12 * 60), isFalse);
  });

  test('a same-day window and the JSON round trip', () {
    const s = AppSettings(
      quietHours: true,
      quietStartMinutes: 13 * 60,
      quietEndMinutes: 15 * 60,
      kahfReminder: true,
    );
    expect(s.isQuietAt(14 * 60), isTrue);
    expect(s.isQuietAt(15 * 60), isFalse);
    final back = AppSettings.fromJson(s.toJson());
    expect(back.quietHours, isTrue);
    expect(back.quietStartMinutes, 13 * 60);
    expect(back.quietEndMinutes, 15 * 60);
    expect(back.kahfReminder, isTrue);
  });
}
