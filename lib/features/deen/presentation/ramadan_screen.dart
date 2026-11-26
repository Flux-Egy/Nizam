import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/time/day.dart';
import '../../../core/time/hijri.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../domain/ramadan.dart';

final ramadanLogProvider = NotifierProvider<RamadanController, RamadanLog>(
  RamadanController.new,
);

class RamadanController extends Notifier<RamadanLog> {
  static String _key(int year) => 'ramadan_log_$year';

  @override
  RamadanLog build() {
    final year = ramadanYearFor(hijriOf(ref.watch(todayProvider)));
    return RamadanLog.decode(
      ref.watch(sharedPreferencesProvider).getString(_key(year)),
      year,
    );
  }

  Future<void> _save(RamadanLog next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_key(next.year), next.encode());
  }

  Future<void> toggleFast(int day) => _save(state.toggleFast(day));
  Future<void> toggleTaraweeh(int day) => _save(state.toggleTaraweeh(day));
}

/// Ramadan mode: a 30-day fasting and taraweeh tracker.
class RamadanScreen extends ConsumerWidget {
  const RamadanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = dateOnly(ref.watch(todayProvider));
    final hijri = hijriOf(today);
    final log = ref.watch(ramadanLogProvider);
    final controller = ref.read(ramadanLogProvider.notifier);
    final inRamadan = isRamadan(hijri);
    final status = inRamadan
        ? l10n.ramadanDayOf(hijri.day)
        : l10n.ramadanStartsIn(
            dateOnly(gregorianOfHijri(HijriDate(log.year, ramadanMonth, 1)))
                .difference(today)
                .inDays,
          );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ramadanTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.ramadanSummary(log.fasted.length, log.taraweeh.length),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (var day = 1; day <= 30; day++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: AppCard(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        l10n.ramadanDayLabel(day),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: inRamadan && hijri.day == day
                              ? FontWeight.w900
                              : null,
                        ),
                      ),
                    ),
                    FilterChip(
                      key: Key('ramadan-fast-$day'),
                      label: Text(l10n.ramadanFasted),
                      selected: log.fasted.contains(day),
                      onSelected: (_) => controller.toggleFast(day),
                    ),
                    FilterChip(
                      key: Key('ramadan-taraweeh-$day'),
                      label: Text(l10n.ramadanTaraweeh),
                      selected: log.taraweeh.contains(day),
                      onSelected: (_) => controller.toggleTaraweeh(day),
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
