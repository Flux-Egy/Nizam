import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/health.dart';
import 'health_providers.dart';

String mealTypeLabel(AppLocalizations l10n, MealType type) => switch (type) {
  MealType.breakfast => l10n.mealBreakfast,
  MealType.lunch => l10n.mealLunch,
  MealType.dinner => l10n.mealDinner,
  MealType.snack => l10n.mealSnack,
};

/// Water and food for today.
class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final log = ref.watch(todayLogProvider);
    final meals = ref.watch(todayMealsProvider);
    final actions = ref.read(healthActionsProvider);
    final calories = meals.fold(0, (sum, m) => sum + m.calories);
    final protein = meals.fold(0, (sum, m) => sum + m.proteinGrams);
    final waterTarget = settings.waterTargetGlasses;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.nutritionTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          useRootNavigator: true,
          isScrollControlled: true,
          builder: (_) => const _MealSheet(),
        ),
        icon: const Icon(Icons.restaurant_rounded),
        label: Text(l10n.addMeal),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.water,
                  icon: Icons.water_drop_rounded,
                ),
                Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: l10n.decrease,
                      onPressed: log.waterGlasses > 0
                          ? () => actions.addWater(-1)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            waterTarget > 0
                                ? '${log.waterGlasses} / $waterTarget'
                                : '${log.waterGlasses}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: context.colors.blue,
                            ),
                          ),
                          Text(l10n.glasses, style: theme.textTheme.labelMedium),
                        ],
                      ),
                    ),
                    IconButton.filled(
                      tooltip: l10n.addGlass,
                      onPressed: () => actions.addWater(1),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                if (waterTarget > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (log.waterGlasses / waterTarget)
                          .clamp(0, 1)
                          .toDouble(),
                      color: context.colors.blue,
                      backgroundColor: scheme.surfaceContainerHighest,
                      minHeight: 8,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.todayFood,
                  icon: Icons.restaurant_menu_rounded,
                ),
                Text(
                  [
                    settings.calorieTarget > 0
                        ? l10n.caloriesOfTarget(calories, settings.calorieTarget)
                        : l10n.caloriesTotal(calories),
                    settings.proteinTarget > 0
                        ? l10n.proteinOfTarget(protein, settings.proteinTarget)
                        : l10n.proteinTotal(protein),
                  ].join(' · '),
                  style: theme.textTheme.titleSmall,
                ),
                if (meals.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.mealsEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final m in meals)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(m.name),
                    subtitle: Text(
                      '${mealTypeLabel(l10n, m.type)} · '
                      '${l10n.caloriesTotal(m.calories)} · '
                      '${l10n.proteinTotal(m.proteinGrams)}',
                    ),
                    trailing: IconButton(
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => actions.deleteMeal(m.id),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MealSheet extends ConsumerStatefulWidget {
  const _MealSheet();

  @override
  ConsumerState<_MealSheet> createState() => _MealSheetState();
}

class _MealSheetState extends ConsumerState<_MealSheet> {
  final TextEditingController _name = TextEditingController();
  MealType _type = MealType.lunch;
  int _calories = 0;
  int _protein = 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addMeal,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.mealNameHint),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final type in MealType.values)
                  ChoiceChip(
                    label: Text(mealTypeLabel(l10n, type)),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            NumberStepper(
              label: l10n.calories,
              value: _calories,
              step: 50,
              max: 5000,
              onChanged: (v) => setState(() => _calories = v),
            ),
            NumberStepper(
              label: l10n.proteinGrams,
              value: _protein,
              step: 5,
              max: 500,
              onChanged: (v) => setState(() => _protein = v),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _name.text.trim().isEmpty
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      await ref
                          .read(healthActionsProvider)
                          .addMeal(
                            name: _name.text.trim(),
                            type: _type,
                            calories: _calories,
                            proteinGrams: _protein,
                          );
                      navigator.pop();
                    },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
