import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/time/day.dart';
import '../../../core/time/hijri.dart';
import '../../../core/widgets/weekday_selector.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';
import 'deen_providers.dart';
import 'hijri_labels.dart';

/// The hijri calendar: this month as a grid, the fixed occasions, the next
/// white days, and the fasting-reminder switches.
class HijriScreen extends ConsumerWidget {
  const HijriScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final hijri = hijriOf(today);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.hijriTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _MonthCard(today: today, hijri: hijri),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  key: const Key('open-ramadan'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.nightlight_round),
                  title: Text(l10n.ramadanTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.ramadan),
                ),
                ListTile(
                  key: const Key('open-zakat'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.volunteer_activism_outlined),
                  title: Text(l10n.zakatTitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.zakat),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _OccasionsCard(),
          const SizedBox(height: 12),
          const _WhiteDaysCard(),
          const SizedBox(height: 12),
          const _FastingCard(),
          const SizedBox(height: 8),
          Text(
            l10n.hijriTabularNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.today, required this.hijri});

  final DateTime today;
  final HijriDate hijri;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final length = hijriMonthLength(hijri.year, hijri.month);
    final first = gregorianOfHijri(HijriDate(hijri.year, hijri.month, 1));
    final offset = weekdayDisplayOrder.indexOf(first.weekday);
    final occasionDays = {
      for (final o in islamicOccasions)
        if (o.month == hijri.month) o.day,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title:
                '${hijri.month.hijriMonthName(l10n)} ${hijri.year}',
            icon: Icons.nightlight_round,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final weekday in weekdayDisplayOrder)
                Expanded(
                  child: Center(
                    child: Text(
                      weekdayLabel(
                        weekday,
                        Localizations.localeOf(context).languageCode,
                        narrow: true,
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.1,
            children: [
              for (var i = 0; i < offset; i++) const SizedBox.shrink(),
              for (var day = 1; day <= length; day++)
                _DayCell(
                  day: day,
                  isToday: day == hijri.day,
                  isWhite: day >= 13 && day <= 15,
                  isOccasion: occasionDays.contains(day),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.circle, size: 8, color: colors.amber),
              const SizedBox(width: 4),
              Text(l10n.hijriOccasionMark, style: theme.textTheme.labelSmall),
              const SizedBox(width: 12),
              Icon(Icons.circle_outlined, size: 8, color: colors.blue),
              const SizedBox(width: 4),
              Text(l10n.hijriWhiteDays, style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }

}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isWhite,
    required this.isOccasion,
  });

  final int day;
  final bool isToday;
  final bool isWhite;
  final bool isOccasion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.colors;
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isToday ? colors.green.withValues(alpha: 0.25) : null,
            border: isWhite && !isToday
                ? Border.all(color: colors.blue.withValues(alpha: 0.6))
                : null,
          ),
          child: Center(
            child: Text(
              '$day',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isToday ? FontWeight.w800 : null,
              ),
            ),
          ),
        ),
        if (isOccasion)
          Positioned(
            bottom: 2,
            child: Icon(Icons.circle, size: 5, color: colors.amber),
          ),
      ],
    );
  }
}

class _OccasionsCard extends ConsumerWidget {
  const _OccasionsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final hijri = hijriOf(today);

    // This year's occasions, plus the new year if it already passed.
    final entries = <(IslamicOccasion, DateTime)>[
      for (final o in islamicOccasions)
        (o, gregorianOfHijri(HijriDate(hijri.year, o.month, o.day))),
    ];
    final upcoming = entries.where((e) => !e.$2.isBefore(today)).toList();
    if (upcoming.isEmpty) {
      final next = islamicOccasions.first;
      upcoming.add((next, gregorianOfHijri(HijriDate(hijri.year + 1, 1, 1))));
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.hijriOccasions,
            icon: Icons.star_outline_rounded,
          ),
          const SizedBox(height: 4),
          for (final (occasion, day) in upcoming.take(4))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.star_outline_rounded,
                color: context.colors.amber,
              ),
              title: Text(occasion.label(l10n)),
              trailing: Text(
                daysBetween(today, day) == 0
                    ? l10n.today
                    : l10n.daysCount(daysBetween(today, day)),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WhiteDaysCard extends ConsumerWidget {
  const _WhiteDaysCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final days = nextWhiteDays(today, 3);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.hijriWhiteDays,
            icon: Icons.brightness_2_outlined,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.hijriWhiteDaysHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: AppCard(
                    highlighted: isSameDay(day, today),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        Text(
                          '${day.day}/${day.month}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${hijriOf(day).day} ${hijriOf(day).month.hijriMonthName(l10n)}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FastingCard extends ConsumerWidget {
  const _FastingCard();

  Future<void> _resync(WidgetRef ref) {
    return ref
        .read(fastingReminderSchedulerProvider)
        .resync(ref.read(settingsProvider), ref.read(clockProvider)());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);

    Future<void> toggle(bool monThu, bool white) async {
      if (settings.fastingMonThuReminders != monThu) {
        await ref
            .read(settingsProvider.notifier)
            .setFastingMonThuReminders(monThu);
      }
      if (settings.fastingWhiteDayReminders != white) {
        await ref
            .read(settingsProvider.notifier)
            .setFastingWhiteDayReminders(white);
      }
      await _resync(ref);
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.fastingReminders,
            icon: Icons.notifications_outlined,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.fastingMonThu),
            value: settings.fastingMonThuReminders,
            onChanged: (v) =>
                toggle(v, settings.fastingWhiteDayReminders),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.fastingWhiteDays),
            value: settings.fastingWhiteDayReminders,
            onChanged: (v) =>
                toggle(settings.fastingMonThuReminders, v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.kahfReminderSwitch),
            value: settings.kahfReminder,
            onChanged: (v) async {
              await ref.read(settingsProvider.notifier).setKahfReminder(v);
              await _resync(ref);
            },
          ),
        ],
      ),
    );
  }
}
