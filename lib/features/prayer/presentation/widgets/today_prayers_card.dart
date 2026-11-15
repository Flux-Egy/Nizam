import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/nizam_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/prayer.dart';
import '../prayer_labels.dart';
import '../prayer_providers.dart';
import '../prayer_record_sheet.dart';

/// Today's five prayers with their times. Tick one to log it as prayed on
/// time; tap the row for more (congregation, made up late, missed).
///
/// Shown on the worship tab and, once a location is set, on Home
/// ([showSeeAll]).
class TodayPrayersCard extends ConsumerWidget {
  const TodayPrayersCard({
    super.key,
    this.showSeeAll = false,
    this.compact = false,
  });

  final bool showSeeAll;

  /// One row of five columns (Home) instead of five rows.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final slots = ref.watch(todayPrayersProvider);
    if (slots == null) return const SizedBox.shrink();
    final started = slots.where((s) => s.hasStarted).length;
    final prayed = slots.where((s) => s.isPrayed).length;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: l10n.todayPrayersTitle,
            icon: Icons.mosque_rounded,
            actionLabel: showSeeAll ? l10n.seeAll : null,
            onAction: showSeeAll ? () => context.go(AppRoutes.deen) : null,
          ),
          if (started > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 4, end: 8),
              child: Text(
                l10n.prayersProgress(prayed, started),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (compact)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8, top: 4),
              child: Row(
                children: [
                  for (final slot in slots)
                    Expanded(
                      child: _PrayerColumn(key: ValueKey(slot.prayer), slot: slot),
                    ),
                ],
              ),
            )
          else
            for (final slot in slots)
              _PrayerRow(key: ValueKey(slot.prayer), slot: slot),
        ],
      ),
    );
  }
}

class _PrayerRow extends ConsumerWidget {
  const _PrayerRow({super.key, required this.slot});

  final PrayerSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final record = slot.record;

    final (String status, Color statusColor) = switch (record?.status) {
      _ when !slot.hasStarted => (
        slot.isNext ? l10n.nextPrayer : l10n.prayerNotYet,
        slot.isNext ? scheme.primary : scheme.onSurfaceVariant,
      ),
      null => (l10n.prayerNotLogged, scheme.onSurfaceVariant),
      PrayerStatus.onTime => (
        record!.inCongregation
            ? l10n.prayerOnTimeInCongregation
            : l10n.prayerStatusOnTime,
        context.colors.success,
      ),
      PrayerStatus.late => (l10n.prayerStatusLate, context.colors.orange),
      PrayerStatus.missed => (l10n.prayerStatusMissed, scheme.error),
    };

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: slot.hasStarted
          ? () => showPrayerRecordSheet(
              context,
              day: today,
              prayer: slot.prayer,
              record: record,
            )
          : null,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 6, bottom: 6, end: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prayerName(l10n, slot.prayer, today),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: slot.isNext
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                  Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              DateFormat.jm(l10n.localeName).format(slot.time),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: slot.isNext ? scheme.primary : null,
              ),
            ),
            const SizedBox(width: 12),
            PrayerCheckButton(
              done: slot.isPrayed,
              enabled: slot.hasStarted,
              onTap: () => ref
                  .read(prayerControllerProvider)
                  .setRecord(
                    today,
                    slot.prayer,
                    // Ticking logs "on time"; unticking clears the log.
                    slot.isPrayed
                        ? null
                        : const PrayerRecord(status: PrayerStatus.onTime),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A prayer as a narrow column: name, time and tick (the Home card).
class _PrayerColumn extends ConsumerWidget {
  const _PrayerColumn({super.key, required this.slot});

  final PrayerSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = ref.watch(todayProvider);
    final highlight = slot.isNext ? scheme.primary : null;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: slot.hasStarted
          ? () => showPrayerRecordSheet(
              context,
              day: today,
              prayer: slot.prayer,
              record: slot.record,
            )
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: slot.isNext
              ? scheme.primaryContainer.withValues(alpha: 0.5)
              : null,
        ),
        child: Column(
          children: [
            Text(
              prayerName(l10n, slot.prayer, today),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: highlight,
              ),
            ),
            Text(
              DateFormat.jm(l10n.localeName).format(slot.time),
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: highlight ?? scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            PrayerCheckButton(
              done: slot.isPrayed,
              enabled: slot.hasStarted,
              size: 30,
              onTap: () => ref
                  .read(prayerControllerProvider)
                  .setRecord(
                    today,
                    slot.prayer,
                    slot.isPrayed
                        ? null
                        : const PrayerRecord(status: PrayerStatus.onTime),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round tick button. Disabled (faded) for prayers whose time has not
/// come yet.
class PrayerCheckButton extends StatelessWidget {
  const PrayerCheckButton({
    super.key,
    required this.done,
    required this.onTap,
    this.enabled = true,
    this.size = 36,
  });

  final bool done;
  final bool enabled;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = enabled
        ? context.colors.success
        : Theme.of(context).colorScheme.outlineVariant;
    return Semantics(
      button: true,
      enabled: enabled,
      checked: done,
      label: context.l10n.prayerMarkPrayed,
      child: InkResponse(
        onTap: enabled ? onTap : null,
        radius: size * 0.7,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? color : color.withValues(alpha: 0),
            border: Border.all(color: color, width: 2.2),
          ),
          child: AnimatedScale(
            scale: done ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: Icon(
              Icons.check_rounded,
              color: context.colors.onFill(color),
              size: size * 0.6,
            ),
          ),
        ),
      ),
    );
  }
}
