/// Gold nisab: 85 grams of pure gold.
const double zakatNisabGoldGrams = 85;

/// Zakat rate on wealth held for a lunar year.
const double zakatRate = 0.025;

class ZakatResult {
  const ZakatResult({
    required this.netWealth,
    required this.nisab,
    required this.due,
  });

  final double netWealth;
  final double nisab;

  /// Zakat to pay. Zero when wealth is below the nisab.
  final double due;

  bool get reachesNisab => due > 0;
}

/// A simple zakat estimate: cash, other savings and gold, minus debts due
/// now. The user supplies today's gold price per gram.
ZakatResult calculateZakat({
  required double cash,
  required double goldGrams,
  required double goldPricePerGram,
  double otherAssets = 0,
  double debts = 0,
}) {
  final assets = cash + otherAssets + goldGrams * goldPricePerGram;
  final net = (assets - debts).clamp(0, double.infinity).toDouble();
  final nisab = zakatNisabGoldGrams * goldPricePerGram;
  final reached = goldPricePerGram > 0 && net >= nisab && net > 0;
  return ZakatResult(
    netWealth: net,
    nisab: nisab,
    due: reached ? net * zakatRate : 0,
  );
}
