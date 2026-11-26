import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../money/domain/money.dart';
import '../../money/presentation/money_labels.dart';
import '../domain/app_settings.dart';
import 'settings_controller.dart';

/// Everything about how the money section behaves and what it shows.
class FinanceSettingsScreen extends ConsumerWidget {
  const FinanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final enabled = settings.moneyEnabled;
    final budgetOn = settings.budgetMode != BudgetMode.none;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.financeSettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SwitchListTile(
              secondary: const Icon(Icons.account_balance_wallet_outlined),
              title: Text(l10n.financeEnable),
              subtitle: Text(l10n.financeEnableHint),
              value: enabled,
              onChanged: (v) =>
                  controller.change((s) => s.copyWith(moneyEnabled: v)),
            ),
          ),
          if (enabled) ...[
            _Heading(l10n.financeBudgetMode),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<BudgetMode>(
                    segments: [
                      ButtonSegment(
                        value: BudgetMode.monthly,
                        label: Text(l10n.financeModeMonthly),
                      ),
                      ButtonSegment(
                        value: BudgetMode.weekly,
                        label: Text(l10n.financeModeWeekly),
                      ),
                      ButtonSegment(
                        value: BudgetMode.none,
                        label: Text(l10n.financeModeNone),
                      ),
                    ],
                    selected: {settings.budgetMode},
                    onSelectionChanged: (s) => controller.change(
                      (v) => v.copyWith(budgetMode: s.first),
                    ),
                  ),
                  if (settings.budgetMode == BudgetMode.weekly) ...[
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.payments_outlined),
                      title: Text(l10n.moneySetWeeklyBudget),
                      subtitle: Text(
                        settings.weeklyBudgetCents > 0
                            ? formatCents(settings.weeklyBudgetCents)
                            : l10n.moneyNoBudget,
                      ),
                      trailing: const Icon(Icons.edit_outlined, size: 20),
                      onTap: () => _editAmount(
                        context,
                        title: l10n.moneySetWeeklyBudget,
                        current: settings.weeklyBudgetCents,
                        onSave: (cents) => controller.change(
                          (s) => s.copyWith(weeklyBudgetCents: cents ?? 0),
                        ),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_rounded),
                      title: Text(l10n.financeWeekStart),
                      trailing: DropdownButton<int>(
                        value: settings.weekStartDay,
                        underline: const SizedBox.shrink(),
                        items: [
                          for (var d = 1; d <= 7; d++)
                            DropdownMenuItem(
                              value: d,
                              // 1 Jan 2024 was a Monday.
                              child: Text(
                                DateFormat.EEEE(context.languageCode)
                                    .format(DateTime(2024, 1, d)),
                              ),
                            ),
                        ],
                        onChanged: (d) {
                          if (d != null) {
                            controller.change((s) => s.copyWith(weekStartDay: d));
                          }
                        },
                      ),
                    ),
                  ],
                  if (!budgetOn)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        l10n.financeNoBudgetHint,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
            _Heading(l10n.financeCategoryLimits),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (final category in ExpenseCategory.values)
                    ListTile(
                      leading: Icon(category.icon),
                      title: Text(category.label(l10n)),
                      subtitle: Text(
                        settings.categoryBudgets.containsKey(category.name)
                            ? formatCents(settings.categoryBudgets[category.name]!)
                            : l10n.financeNoLimit,
                      ),
                      trailing: settings.categoryBudgets.containsKey(category.name)
                          ? IconButton(
                              tooltip: l10n.delete,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () =>
                                  controller.setCategoryBudget(category.name, null),
                            )
                          : const Icon(Icons.add_rounded),
                      onTap: () => _editAmount(
                        context,
                        title: category.label(l10n),
                        current: settings.categoryBudgets[category.name] ?? 0,
                        onSave: (cents) =>
                            controller.setCategoryBudget(category.name, cents),
                      ),
                    ),
                ],
              ),
            ),
            _Heading(l10n.financeDisplay),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(l10n.financeShowBudget),
                    value: settings.moneyShowBudget,
                    onChanged: budgetOn
                        ? (v) => controller
                              .change((s) => s.copyWith(moneyShowBudget: v))
                        : null,
                  ),
                  SwitchListTile(
                    title: Text(l10n.financeShowChart),
                    value: settings.moneyShowChart,
                    onChanged: (v) =>
                        controller.change((s) => s.copyWith(moneyShowChart: v)),
                  ),
                  SwitchListTile(
                    title: Text(l10n.financeShowGoals),
                    value: settings.moneyShowGoals,
                    onChanged: (v) =>
                        controller.change((s) => s.copyWith(moneyShowGoals: v)),
                  ),
                  SwitchListTile(
                    title: Text(l10n.financeShowDebts),
                    value: settings.moneyShowDebts,
                    onChanged: (v) =>
                        controller.change((s) => s.copyWith(moneyShowDebts: v)),
                  ),
                  SwitchListTile(
                    title: Text(l10n.financeShowRecent),
                    value: settings.moneyShowRecent,
                    onChanged: (v) =>
                        controller.change((s) => s.copyWith(moneyShowRecent: v)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> _editAmount(
  BuildContext context, {
  required String title,
  required int current,
  required Future<void> Function(int? cents) onSave,
}) async {
  final l10n = context.l10n;
  final field = TextEditingController(
    text: current > 0 ? egpOf(current).toString() : '',
  );
  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: field,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        decoration: InputDecoration(labelText: l10n.moneyBudget),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  final text = field.text.replaceAll(',', '').trim();
  field.dispose();
  if (saved != true) return;
  final value = double.tryParse(text);
  await onSave(value == null || value <= 0 ? null : centsOf(value));
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w800,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
