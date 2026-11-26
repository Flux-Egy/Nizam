import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/utils/ids.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/money.dart';
import 'money_labels.dart';
import 'money_providers.dart';

/// Opens the sheet for adding an expense.
Future<void> showExpenseEditor(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => const ExpenseEditorSheet(),
  );
}

/// Opens the sheet for setting the overall monthly budget.
Future<void> showBudgetEditor(
  BuildContext context, {
  Budget? current,
  bool weekly = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => BudgetEditorSheet(current: current, weekly: weekly),
  );
}

/// Opens the sheet for creating or editing a savings goal.
Future<void> showGoalEditor(BuildContext context, {SavingsGoal? goal}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => GoalEditorSheet(goal: goal),
  );
}

/// Opens the sheet for adding an amount to a savings goal.
Future<void> showContributionEditor(BuildContext context, {required SavingsGoal goal}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => ContributionSheet(goal: goal),
  );
}

/// Opens the sheet for recording a debt.
Future<void> showDebtEditor(BuildContext context, {Debt? debt}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => DebtEditorSheet(debt: debt),
  );
}

int? _parseCents(String input) {
  final cleaned = input.replaceAll(',', '').trim();
  final value = double.tryParse(cleaned);
  if (value == null || value <= 0) return null;
  return centsOf(value);
}

class ExpenseEditorSheet extends ConsumerStatefulWidget {
  const ExpenseEditorSheet({super.key});

  @override
  ConsumerState<ExpenseEditorSheet> createState() => _ExpenseEditorSheetState();
}

class _ExpenseEditorSheetState extends ConsumerState<ExpenseEditorSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.food;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cents = _parseCents(_amount.text);
    if (cents == null) return;
    final now = ref.read(clockProvider)();
    final today = ref.read(todayProvider);
    await ref
        .read(moneyRepositoryProvider)
        .addExpense(
          Expense(
            id: newId(),
            day: today,
            amountCents: cents,
            category: _category,
            note: _note.text.trim(),
            createdAt: now,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.moneyAddExpense, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.moneyAmount,
              prefixIcon: const Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in ExpenseCategory.values)
                ChoiceChip(
                  avatar: Icon(category.icon, size: 18),
                  label: Text(category.label(l10n)),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: InputDecoration(
              labelText: l10n.moneyNote,
              prefixIcon: const Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

class BudgetEditorSheet extends ConsumerStatefulWidget {
  const BudgetEditorSheet({super.key, this.current, this.weekly = false});

  final Budget? current;

  /// Edits the weekly budget (kept in settings) instead of the monthly one.
  final bool weekly;

  @override
  ConsumerState<BudgetEditorSheet> createState() => _BudgetEditorSheetState();
}

class _BudgetEditorSheetState extends ConsumerState<BudgetEditorSheet> {
  late final TextEditingController _amount;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.weekly
          ? _initialWeekly()
          : widget.current == null
          ? ''
          : egpOf(widget.current!.amountCents).toString(),
    );
  }

  String _initialWeekly() {
    final cents = ref.read(settingsProvider).weeklyBudgetCents;
    return cents <= 0 ? '' : egpOf(cents).toString();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cents = _parseCents(_amount.text);
    if (cents == null) return;
    if (widget.weekly) {
      await ref
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(weeklyBudgetCents: cents));
      if (mounted) Navigator.of(context).pop();
      return;
    }
    await ref
        .read(moneyRepositoryProvider)
        .setBudget(
          Budget(
            month: ref.read(currentMonthKeyProvider),
            amountCents: cents,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.weekly ? l10n.moneySetWeeklyBudget : l10n.moneySetBudget,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.moneyBudget,
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

class GoalEditorSheet extends ConsumerStatefulWidget {
  const GoalEditorSheet({super.key, this.goal});

  final SavingsGoal? goal;

  @override
  ConsumerState<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends ConsumerState<GoalEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _target;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.goal?.name ?? '');
    _target = TextEditingController(
      text: widget.goal == null ? '' : egpOf(widget.goal!.targetCents).toString(),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final cents = _parseCents(_target.text);
    if (name.isEmpty || cents == null) return;
    final existing = widget.goal;
    await ref
        .read(moneyRepositoryProvider)
        .saveGoal(
          existing == null
              ? SavingsGoal(
                  id: newId(),
                  name: name,
                  targetCents: cents,
                  createdAt: ref.read(clockProvider)(),
                )
              : existing.copyWith(name: name, targetCents: cents),
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.goal;
    if (existing == null) return;
    await ref.read(moneyRepositoryProvider).deleteGoal(existing.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.goal == null ? l10n.moneyAddGoal : l10n.edit,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            autofocus: widget.goal == null,
            decoration: InputDecoration(
              labelText: l10n.moneyGoalName,
              prefixIcon: const Icon(Icons.savings_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.moneyGoalTarget,
              prefixIcon: const Icon(Icons.flag_outlined),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.save),
          ),
          if (widget.goal != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _delete,
              icon: Icon(Icons.delete_outline_rounded, color: context.colors.red),
              label: Text(l10n.delete),
            ),
          ],
        ],
      ),
    );
  }
}

class ContributionSheet extends ConsumerStatefulWidget {
  const ContributionSheet({super.key, required this.goal});

  final SavingsGoal goal;

  @override
  ConsumerState<ContributionSheet> createState() => _ContributionSheetState();
}

class _ContributionSheetState extends ConsumerState<ContributionSheet> {
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cents = _parseCents(_amount.text);
    if (cents == null) return;
    final goal = widget.goal;
    final saved = goal.savedCents + cents;
    await ref
        .read(moneyRepositoryProvider)
        .saveGoal(
          goal.copyWith(savedCents: saved, isDone: saved >= goal.targetCents),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.goal.name, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.moneyGoalAdd,
              prefixIcon: const Icon(Icons.add_card_rounded),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

class DebtEditorSheet extends ConsumerStatefulWidget {
  const DebtEditorSheet({super.key, this.debt});

  final Debt? debt;

  @override
  ConsumerState<DebtEditorSheet> createState() => _DebtEditorSheetState();
}

class _DebtEditorSheetState extends ConsumerState<DebtEditorSheet> {
  late final TextEditingController _person;
  late final TextEditingController _amount;
  DebtDirection _direction = DebtDirection.iOwe;

  @override
  void initState() {
    super.initState();
    _person = TextEditingController(text: widget.debt?.person ?? '');
    _amount = TextEditingController(
      text: widget.debt == null ? '' : egpOf(widget.debt!.amountCents).toString(),
    );
    _direction = widget.debt?.direction ?? DebtDirection.iOwe;
  }

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final person = _person.text.trim();
    final cents = _parseCents(_amount.text);
    if (person.isEmpty || cents == null) return;
    final existing = widget.debt;
    await ref
        .read(moneyRepositoryProvider)
        .saveDebt(
          existing == null
              ? Debt(
                  id: newId(),
                  person: person,
                  direction: _direction,
                  amountCents: cents,
                  createdAt: ref.read(clockProvider)(),
                )
              : existing.copyWith(
                  person: person,
                  amountCents: cents,
                  direction: _direction,
                ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.debt;
    if (existing == null) return;
    await ref.read(moneyRepositoryProvider).deleteDebt(existing.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.debt == null ? l10n.moneyAddDebt : l10n.edit,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _person,
            autofocus: widget.debt == null,
            decoration: InputDecoration(
              labelText: l10n.moneyDebtPerson,
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.moneyAmount,
              prefixIcon: const Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<DebtDirection>(
            segments: [
              ButtonSegment(
                value: DebtDirection.iOwe,
                label: Text(l10n.moneyIOwe),
                icon: const Icon(Icons.call_made_rounded),
              ),
              ButtonSegment(
                value: DebtDirection.owedToMe,
                label: Text(l10n.moneyOwedToMe),
                icon: const Icon(Icons.call_received_rounded),
              ),
            ],
            selected: {_direction},
            onSelectionChanged: (s) => setState(() => _direction = s.first),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.save),
          ),
          if (widget.debt != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _delete,
              icon: Icon(Icons.delete_outline_rounded, color: context.colors.red),
              label: Text(l10n.delete),
            ),
          ],
        ],
      ),
    );
  }
}
