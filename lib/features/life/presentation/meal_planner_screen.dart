import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/day.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/life.dart';
import 'life_providers.dart';

/// The weekly meal planner and the grocery list.
class MealPlannerScreen extends ConsumerWidget {
  const MealPlannerScreen({super.key});

  static const _slots = [0, 1, 2, 3];

  String _slotLabel(AppLocalizations l10n, int slot) => switch (slot) {
    0 => l10n.mealBreakfast,
    1 => l10n.mealLunch,
    2 => l10n.mealDinner,
    _ => l10n.mealSnack,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final weekStart = ref.watch(mealPlanWeekProvider);
    final meals = ref.watch(mealPlanProvider).value ?? const [];
    final groceries = ref.watch(groceriesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mealPlannerTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () =>
                    ref.read(mealPlanWeekProvider.notifier).shift(-7),
              ),
              Expanded(
                child: Text(
                  '${DateFormat.MMMd(l10n.localeName).format(weekStart)} – '
                  '${DateFormat.MMMd(l10n.localeName).format(addDays(weekStart, 6))}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () =>
                    ref.read(mealPlanWeekProvider.notifier).shift(7),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var d = 0; d < 7; d++) ...[
            Builder(
              builder: (context) {
                final day = addDays(weekStart, d);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 6),
                      child: Text(
                        DateFormat.EEEE(l10n.localeName).format(day),
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    for (final slot in _slots)
                      _MealSlotTile(
                        label: _slotLabel(l10n, slot),
                        meal: meals
                            .where(
                              (m) =>
                                  dayKey(m.day) == dayKey(day) &&
                                  m.slot == slot,
                            )
                            .firstOrNull,
                        onTap: () => _editMeal(context, ref, day, slot),
                      ),
                  ],
                );
              },
            ),
          ],
          const SizedBox(height: 20),
          _GrocerySection(groceries: groceries),
        ],
      ),
    );
  }

  Future<void> _editMeal(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
    int slot,
  ) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_slotLabel(l10n, slot)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.mealNameHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) {
      await ref.read(lifeRepositoryProvider).planMeal(day, slot, name);
    }
  }
}

class _MealSlotTile extends StatelessWidget {
  const _MealSlotTile({
    required this.label,
    required this.meal,
    required this.onTap,
  });

  final String label;
  final PlannedMeal? meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: onTap,
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: Text(
                meal?.name ?? l10n.mealEmpty,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: meal == null
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : null,
                  fontStyle: meal == null ? FontStyle.italic : null,
                ),
              ),
            ),
            Icon(
              meal == null
                  ? Icons.add_circle_outline_rounded
                  : Icons.edit_outlined,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _GrocerySection extends ConsumerStatefulWidget {
  const _GrocerySection({required this.groceries});

  final List<GroceryItem> groceries;

  @override
  ConsumerState<_GrocerySection> createState() => _GrocerySectionState();
}

class _GrocerySectionState extends ConsumerState<_GrocerySection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    await ref.read(lifeRepositoryProvider).addGroceryItem(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.groceryTitle,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (widget.groceries.any((g) => g.isDone))
                TextButton(
                  onPressed: () =>
                      ref.read(lifeRepositoryProvider).clearDoneGroceries(),
                  child: Text(l10n.groceryClearDone),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: InputDecoration(hintText: l10n.groceryHint),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _add(),
                ),
              ),
              IconButton(onPressed: _add, icon: const Icon(Icons.add_rounded)),
            ],
          ),
          if (widget.groceries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.groceryEmpty,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final item in widget.groceries)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: item.isDone,
                onChanged: (_) =>
                    ref.read(lifeRepositoryProvider).toggleGroceryItem(item),
                title: Text(
                  item.name,
                  style: TextStyle(
                    decoration: item.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
