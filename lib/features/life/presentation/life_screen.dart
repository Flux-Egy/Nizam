import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/life.dart';
import 'life_providers.dart';

/// The hub for the small personal lists: books, ideas, meals and goals.
class LifeScreen extends ConsumerWidget {
  const LifeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final books = ref.watch(booksProvider).value ?? const [];
    final reading = books.where((b) => b.status == BookStatus.reading).length;
    final ideas = ref.watch(ideasProvider).value?.length ?? 0;
    final goals = ref.watch(yearlyGoalsProvider).value ?? const [];
    final groceries = ref.watch(groceriesProvider).value ?? const [];
    final groceriesLeft = groceries.where((g) => !g.isDone).length;

    final items = [
      (
        Icons.menu_book_rounded,
        l10n.booksTitle,
        reading == 0
            ? l10n.booksCount(books.length)
            : l10n.booksReading(reading, books.length),
        AppRoutes.books,
        colors.purple,
      ),
      (
        Icons.lightbulb_outline_rounded,
        l10n.ideasTitle,
        l10n.ideasCount(ideas),
        AppRoutes.ideas,
        colors.amber,
      ),
      (
        Icons.restaurant_menu_rounded,
        l10n.mealPlannerTitle,
        groceriesLeft == 0
            ? l10n.mealPlannerHint
            : l10n.groceriesLeft(groceriesLeft),
        AppRoutes.mealPlanner,
        colors.green,
      ),
      (
        Icons.flag_rounded,
        l10n.yearlyGoalsTitle,
        l10n.yearlyGoalsCount(goals.length),
        AppRoutes.yearlyGoals,
        colors.blue,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.lifeTitle)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final (icon, title, subtitle, route, color) = items[index];
          return AppCard(
            onTap: () => context.push(route),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          );
        },
      ),
    );
  }
}
