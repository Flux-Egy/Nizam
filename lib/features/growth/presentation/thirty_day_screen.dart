import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/l10n.dart';
import '../domain/thirty_day.dart';

/// The user's 30-day challenges, saved on the phone.
final thirtyDayProvider =
    NotifierProvider<ThirtyDayController, List<ThirtyDayChallenge>>(
      ThirtyDayController.new,
    );

class ThirtyDayController extends Notifier<List<ThirtyDayChallenge>> {
  static const String _key = 'thirty_day_challenges';

  @override
  List<ThirtyDayChallenge> build() => ThirtyDayChallenge.decodeAll(
    ref.watch(sharedPreferencesProvider).getString(_key),
  );

  Future<void> _save(List<ThirtyDayChallenge> next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_key, ThirtyDayChallenge.encodeAll(next));
  }

  Future<void> start(String presetKey, String title, DateTime today) => _save([
    ...state,
    ThirtyDayChallenge(
      id: newId(),
      presetKey: presetKey,
      title: title,
      startDay: dayKey(today),
    ),
  ]);

  Future<void> toggleToday(String id, DateTime today) =>
      _save([for (final c in state) c.id == id ? c.toggle(today) : c]);

  Future<void> remove(String id) => _save([
    for (final c in state)
      if (c.id != id) c,
  ]);
}

class ThirtyDayScreen extends ConsumerWidget {
  const ThirtyDayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = dateOnly(ref.watch(todayProvider));
    final challenges = ref.watch(thirtyDayProvider);

    Future<void> add() async {
      final preset = await showModalBottomSheet<ThirtyDayPreset>(
        context: context,
        builder: (context) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final p in thirtyDayPresets)
                ListTile(
                  key: Key('preset-${p.key}'),
                  title: Text(p.name(l10n.localeName)),
                  onTap: () => Navigator.of(context).pop(p),
                ),
            ],
          ),
        ),
      );
      if (preset == null) return;
      await ref
          .read(thirtyDayProvider.notifier)
          .start(preset.key, preset.name(l10n.localeName), today);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.thirtyDayTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new-thirty-day'),
        onPressed: add,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.thirtyDayNew),
      ),
      body: challenges.isEmpty
          ? EmptyState(
              icon: Icons.flag_rounded,
              title: l10n.thirtyDayEmptyTitle,
              message: l10n.thirtyDayEmptyMessage,
              actionLabel: l10n.thirtyDayNew,
              onAction: add,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final c in challenges)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  c.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.delete,
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => ref
                                    .read(thirtyDayProvider.notifier)
                                    .remove(c.id),
                              ),
                            ],
                          ),
                          Text(
                            c.isComplete
                                ? l10n.thirtyDayDone
                                : l10n.thirtyDayProgress(
                                    c.completed,
                                    c.streak(today),
                                  ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              for (
                                var i = 0;
                                i < ThirtyDayChallenge.length;
                                i++
                              )
                                _Dot(
                                  done: c.doneDays.contains(
                                    dayKey(addDays(c.start, i)),
                                  ),
                                  isToday: c.dayNumber(today) == i + 1,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              for (final m in ThirtyDayChallenge.milestones)
                                Chip(
                                  avatar: Icon(
                                    c.badges.contains(m)
                                        ? Icons.emoji_events_rounded
                                        : Icons.lock_outline_rounded,
                                    size: 16,
                                  ),
                                  label: Text('$m'),
                                ),
                            ],
                          ),
                          if (!c.isOver(today))
                            FilledButton.tonalIcon(
                              key: Key('tick-${c.id}'),
                              onPressed: () => ref
                                  .read(thirtyDayProvider.notifier)
                                  .toggleToday(c.id, today),
                              icon: Icon(
                                c.doneDays.contains(dayKey(today))
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                              ),
                              label: Text(
                                c.doneDays.contains(dayKey(today))
                                    ? l10n.thirtyDayTickedToday
                                    : l10n.thirtyDayTickToday,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.done, required this.isToday});

  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? scheme.primary : scheme.surfaceContainerHighest,
        border: isToday ? Border.all(color: scheme.primary, width: 2) : null,
      ),
    );
  }
}
