import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/time/date_formatting.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/time/day.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/prayer.dart';
import '../prayer_labels.dart';
import '../prayer_providers.dart';
import '../prayer_record_sheet.dart';

/// The last seven days at a glance: one dot per prayer, coloured by how it
/// was prayed. Tap a dot to fix a past day.
class PrayerWeekCard extends ConsumerWidget {
  const PrayerWeekCard({super.key});

  static const int days = 7;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final history = ref.watch(prayerHistoryProvider).value ?? const {};
    final todaySlots = ref.watch(todayPrayersProvider) ?? const [];
    final dayList = [for (var i = days - 1; i >= 0; i--) addDays(today, -i)];

    bool counts(DateTime day, Prayer prayer) =>
        !isSameDay(day, today) ||
        todaySlots.any((s) => s.prayer == prayer && s.hasStarted);

    var total = 0;
    var prayed = 0;
    var onTime = 0;
    for (final day in dayList) {
      for (final prayer in Prayer.values) {
        if (!counts(day, prayer)) continue;
        total++;
        final record = history.recordOf(day, prayer);
        if (record?.isPrayed ?? false) prayed++;
        if (record?.status == PrayerStatus.onTime) onTime++;
      }
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.prayerWeekTitle,
            icon: Icons.calendar_view_week_rounded,
          ),
          Text(
            l10n.prayerWeekSummary(prayed, total, onTime),
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Prayer names down the start edge.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 22),
                  for (final prayer in Prayer.values)
                    SizedBox(
                      height: 30,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          prayerName(l10n, prayer),
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              for (final day in dayList)
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 22,
                        child: Text(
                          shortWeekday(day, l10n.localeName),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isSameDay(day, today)
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight: isSameDay(day, today)
                                ? FontWeight.w800
                                : null,
                          ),
                        ),
                      ),
                      for (final prayer in Prayer.values)
                        SizedBox(
                          height: 30,
                          child: Center(
                            child: _Dot(
                              record: history.recordOf(day, prayer),
                              enabled: counts(day, prayer),
                              onTap: () => showPrayerRecordSheet(
                                context,
                                day: day,
                                prayer: prayer,
                                record: history.recordOf(day, prayer),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.record, required this.enabled, required this.onTap});

  final PrayerRecord? record;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color? fill = switch (record?.status) {
      PrayerStatus.onTime => context.colors.success,
      PrayerStatus.late => context.colors.orange,
      PrayerStatus.missed => scheme.error,
      null => null,
    };
    return InkResponse(
      onTap: enabled ? onTap : null,
      radius: 16,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: fill == null
              ? Border.all(
                  color: enabled ? scheme.outline : scheme.outlineVariant,
                  width: 1.5,
                )
              : null,
        ),
        child: record?.inCongregation ?? false
            ? Icon(
                Icons.groups_rounded,
                size: 12,
                color: context.colors.onFill(fill!),
              )
            : null,
      ),
    );
  }
}
