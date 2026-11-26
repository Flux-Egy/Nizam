import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/zakat.dart';

/// A simple zakat calculator. Nothing is stored.
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  final _cash = TextEditingController();
  final _gold = TextEditingController();
  final _price = TextEditingController();
  final _other = TextEditingController();
  final _debts = TextEditingController();

  @override
  void dispose() {
    for (final c in [_cash, _gold, _price, _other, _debts]) {
      c.dispose();
    }
    super.dispose();
  }

  double _n(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.')) ?? 0;

  Widget _field(String key, TextEditingController c, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      key: Key(key),
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() {}),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final result = calculateZakat(
      cash: _n(_cash),
      goldGrams: _n(_gold),
      goldPricePerGram: _n(_price),
      otherAssets: _n(_other),
      debts: _n(_debts),
    );
    final priceKnown = _n(_price) > 0;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.zakatTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.zakatIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          _field('zakat-cash', _cash, l10n.zakatCash),
          _field('zakat-gold', _gold, l10n.zakatGoldGrams),
          _field('zakat-price', _price, l10n.zakatGoldPrice),
          _field('zakat-other', _other, l10n.zakatOther),
          _field('zakat-debts', _debts, l10n.zakatDebts),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  !priceKnown
                      ? l10n.zakatNeedPrice
                      : result.reachesNisab
                      ? l10n.zakatDue(result.due.toStringAsFixed(2))
                      : l10n.zakatBelowNisab(result.nisab.toStringAsFixed(0)),
                  key: const Key('zakat-result'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(l10n.zakatNote, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
