import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/number_stepper.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/food_catalog.dart';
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
    final energy = ref.watch(energyTodayProvider);
    final calories = energy.eaten;
    final protein = energy.protein;
    final waterTarget = settings.waterTargetGlasses;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.nutritionTitle)),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'quick-food',
            tooltip: l10n.quickAddFood,
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              useRootNavigator: true,
              isScrollControlled: true,
              builder: (_) => const _FoodPicker(),
            ),
            child: const Icon(Icons.bolt_rounded),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'add-meal',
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
        ],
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
                const SizedBox(height: 10),
                _MacroBar(
                  label: l10n.carbs,
                  value: energy.carbs,
                  target: settings.carbTarget,
                  color: context.colors.amber,
                ),
                _MacroBar(
                  label: l10n.fat,
                  value: energy.fat,
                  target: settings.fatTarget,
                  color: context.colors.orange,
                ),
                _MacroBar(
                  label: l10n.protein,
                  value: energy.protein,
                  target: settings.proteinTarget,
                  color: context.colors.red,
                ),
                if (energy.target != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      energy.remaining! >= 0
                          ? l10n.kcalRemainingToday(energy.remaining!)
                          : l10n.kcalOverToday(-energy.remaining!),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: energy.remaining! >= 0
                            ? context.colors.success
                            : scheme.error,
                      ),
                    ),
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
                      '${l10n.macrosShort(m.proteinGrams, m.carbsGrams, m.fatGrams)}',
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
  int _carbs = 0;
  int _fat = 0;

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
            NumberStepper(
              label: l10n.carbsGrams,
              value: _carbs,
              step: 5,
              max: 800,
              onChanged: (v) => setState(() => _carbs = v),
            ),
            NumberStepper(
              label: l10n.fatGrams,
              value: _fat,
              step: 5,
              max: 300,
              onChanged: (v) => setState(() => _fat = v),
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
                            carbsGrams: _carbs,
                            fatGrams: _fat,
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

/// One macronutrient against its target (or just the total).
class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.label,
    required this.value,
    required this.target,
    required this.color,
  });

  final String label;
  final int value;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: theme.textTheme.labelLarge),
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(
                end: target == 0 ? 0 : (value / target).clamp(0, 1).toDouble(),
              ),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                // No target: an empty track (an indeterminate bar would
                // animate forever and waste battery).
                child: LinearProgressIndicator(
                  value: target == 0 ? 0 : v,
                  minHeight: 8,
                  color: color,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              target == 0 ? '$value g' : '$value/$target g',
              textAlign: TextAlign.end,
              style: theme.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Everyday foods: search, pick the servings and the meal, tap to log.
class _FoodPicker extends ConsumerStatefulWidget {
  const _FoodPicker();

  @override
  ConsumerState<_FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends ConsumerState<_FoodPicker> {
  String _query = '';
  int _halfServings = 2;
  MealType _type = MealType.lunch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final language = context.languageCode;
    final q = _query.trim().toLowerCase();
    final foods = [
      for (final f in foodCatalog)
        if (q.isEmpty ||
            f.nameAr.contains(q) ||
            f.nameEn.toLowerCase().contains(q))
          f,
    ];
    final servings = _halfServings / 2;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.quickAddFood,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: l10n.searchFood,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                NumberStepper(
                  label: l10n.servings,
                  value: _halfServings,
                  min: 1,
                  max: 20,
                  format: (v) => v.isEven ? '${v ~/ 2}' : '${v / 2}',
                  onChanged: (v) => setState(() => _halfServings = v),
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final type in MealType.values)
                      ChoiceChip(
                        label: Text(mealTypeLabel(l10n, type)),
                        selected: _type == type,
                        onSelected: (_) => setState(() => _type = type),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: foods.length + 1,
              itemBuilder: (context, i) {
                if (i == foods.length) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.foodEstimatesNote,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  );
                }
                final f = foods[i];
                int scaled(int v) => (v * servings).round();
                return ListTile(
                  title: Text(f.name(language)),
                  subtitle: Text(
                    '${l10n.caloriesTotal(scaled(f.calories))} · '
                    '${l10n.macrosShort(scaled(f.protein), scaled(f.carbs), scaled(f.fat))}',
                  ),
                  trailing: const Icon(Icons.add_circle_outline_rounded),
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    await ref
                        .read(healthActionsProvider)
                        .addMeal(
                          name: servings == 1
                              ? f.name(language)
                              : '${f.name(language)} × ${servings % 1 == 0 ? servings.toInt() : servings}',
                          type: _type,
                          calories: scaled(f.calories),
                          proteinGrams: scaled(f.protein),
                          carbsGrams: scaled(f.carbs),
                          fatGrams: scaled(f.fat),
                        );
                    navigator.pop();
                    messenger.showSnackBar(
                      SnackBar(content: Text(l10n.foodAdded(f.name(language)))),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
