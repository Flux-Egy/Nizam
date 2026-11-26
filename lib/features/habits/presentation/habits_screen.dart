import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import 'habit_editor_sheet.dart';
import 'habit_providers.dart';
import 'widgets/habit_card.dart';

/// The Habits module: habits to build, habits to quit, and the archive.
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final archived = ref.watch(archivedHabitsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.habitsTitle),
        actions: [
          Builder(
            builder: (context) {
              final today = ref.watch(todayProvider);
              final off = ref.watch(
                settingsProvider.select(
                  (s) => s.frozenDays.contains(dayKey(today)),
                ),
              );
              return IconButton(
                key: const Key('day-off'),
                tooltip: off ? l10n.dayOffClear : l10n.dayOffToday,
                icon: Icon(
                  off ? Icons.ac_unit_rounded : Icons.ac_unit_outlined,
                ),
                onPressed: () async {
                  final ok = await ref
                      .read(settingsProvider.notifier)
                      .toggleFrozenDay(today);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        !ok
                            ? l10n.dayOffLimit
                            : off
                            ? l10n.dayOffCleared
                            : l10n.dayOffSet,
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (archived.isNotEmpty)
            IconButton(
              tooltip: l10n.archivedHabits,
              icon: const Icon(Icons.inventory_2_outlined),
              onPressed: () => _showArchive(context),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showHabitEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newHabit),
      ),
      body: AsyncView(
        value: ref.watch(habitOverviewsProvider),
        data: (overviews) {
          if (overviews.isEmpty) {
            return EmptyState(
              icon: Icons.track_changes_rounded,
              title: l10n.habitsEmptyTitle,
              message: l10n.habitsEmptyMessage,
              actionLabel: l10n.newHabit,
              onAction: () => showHabitEditor(context),
            );
          }
          final good = overviews.where((o) => o.habit.isGood).toList();
          final bad = overviews.where((o) => o.habit.isBad).toList();
          var index = 0;
          return ListView(
            // Leave room for the floating button.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              if (good.isNotEmpty) _Section(l10n.habitsGoodSection),
              for (final overview in good)
                Padding(
                  key: ValueKey(overview.habit.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FadeSlideIn(
                    index: index++,
                    child: HabitCard(overview: overview),
                  ),
                ),
              if (bad.isNotEmpty) _Section(l10n.habitsBadSection),
              for (final overview in bad)
                Padding(
                  key: ValueKey(overview.habit.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FadeSlideIn(
                    index: index++,
                    child: HabitCard(overview: overview),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showArchive(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => const _ArchiveSheet(),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Archived habits, each with a button to bring it back.
class _ArchiveSheet extends ConsumerWidget {
  const _ArchiveSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final archived = ref.watch(archivedHabitsProvider).value ?? const [];

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              l10n.archivedHabits,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (archived.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.archiveEmpty, textAlign: TextAlign.center),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final habit in archived)
                  ListTile(
                    leading: HabitAvatar(habit: habit, size: 40),
                    title: Text(habit.name),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/habits/${habit.id}');
                    },
                    trailing: TextButton(
                      onPressed: () => ref
                          .read(habitControllerProvider)
                          .setArchived(habit, false),
                      child: Text(l10n.unarchive),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
