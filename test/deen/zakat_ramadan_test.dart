import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/time/hijri.dart';
import 'package:nizam/features/deen/domain/ramadan.dart';
import 'package:nizam/features/deen/domain/zakat.dart';

void main() {
  test('zakat is 2.5% once wealth reaches the nisab', () {
    final r = calculateZakat(
      cash: 100000,
      goldGrams: 0,
      goldPricePerGram: 1000,
    );
    expect(r.nisab, 85000);
    expect(r.due, 2500);
  });

  test('below nisab and debts reduce wealth', () {
    expect(
      calculateZakat(cash: 50000, goldGrams: 0, goldPricePerGram: 1000).due,
      0,
    );
    expect(
      calculateZakat(
        cash: 100000,
        goldGrams: 0,
        goldPricePerGram: 1000,
        debts: 50000,
      ).due,
      0,
    );
  });

  test('no gold price means no result', () {
    expect(calculateZakat(cash: 1e6, goldGrams: 0, goldPricePerGram: 0).due, 0);
  });

  test('ramadan year and log round trip', () {
    expect(ramadanYearFor(const HijriDate(1448, 10, 3)), 1449);
    expect(ramadanYearFor(const HijriDate(1448, 2, 3)), 1448);
    final log = const RamadanLog(year: 1448).toggleFast(3).toggleTaraweeh(3);
    final back = RamadanLog.decode(log.encode(), 1448);
    expect(back.fasted, {3});
    expect(back.taraweeh, {3});
    expect(RamadanLog.decode(log.encode(), 1449).fasted, isEmpty);
    expect(log.toggleFast(3).fasted, isEmpty);
  });
}
