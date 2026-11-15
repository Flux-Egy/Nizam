import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/nizam_theme.dart';
import '../../../l10n/l10n.dart';
import '../domain/prayer.dart';
import 'prayer_labels.dart';
import 'prayer_providers.dart';

/// Opens the sheet for logging how [prayer] on [day] was prayed.
Future<void> showPrayerRecordSheet(
  BuildContext context, {
  required DateTime day,
  required Prayer prayer,
  PrayerRecord? record,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) =>
        PrayerRecordSheet(day: day, prayer: prayer, record: record),
  );
}

class PrayerRecordSheet extends ConsumerStatefulWidget {
  const PrayerRecordSheet({
    super.key,
    required this.day,
    required this.prayer,
    this.record,
  });

  final DateTime day;
  final Prayer prayer;
  final PrayerRecord? record;

  @override
  ConsumerState<PrayerRecordSheet> createState() => _PrayerRecordSheetState();
}

class _PrayerRecordSheetState extends ConsumerState<PrayerRecordSheet> {
  late bool _inCongregation = widget.record?.inCongregation ?? false;

  Future<void> _save(PrayerRecord? record) async {
    final navigator = Navigator.of(context);
    await ref
        .read(prayerControllerProvider)
        .setRecord(widget.day, widget.prayer, record);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final current = widget.record?.status;

    Widget option(PrayerStatus status, IconData icon, Color color) {
      final selected = current == status;
      return ListTile(
        leading: Icon(icon, color: color),
        title: Text(prayerStatusLabel(l10n, status)),
        trailing: selected ? Icon(Icons.check_rounded, color: color) : null,
        selected: selected,
        onTap: () => _save(
          PrayerRecord(
            status: status,
            // Congregation only makes sense for a prayer that was prayed.
            inCongregation:
                status != PrayerStatus.missed && _inCongregation,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              l10n.prayerRecordTitle(
                prayerName(l10n, widget.prayer, widget.day),
              ),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.groups_rounded),
            title: Text(l10n.inCongregation),
            subtitle: Text(l10n.inCongregationHint),
            value: _inCongregation,
            onChanged: (value) => setState(() => _inCongregation = value),
          ),
          const Divider(),
          option(
            PrayerStatus.onTime,
            Icons.check_circle_rounded,
            context.colors.success,
          ),
          option(PrayerStatus.late, Icons.history_rounded, context.colors.orange),
          option(
            PrayerStatus.missed,
            Icons.cancel_outlined,
            theme.colorScheme.error,
          ),
          if (widget.record != null)
            ListTile(
              leading: const Icon(Icons.undo_rounded),
              title: Text(l10n.prayerClear),
              onTap: () => _save(null),
            ),
        ],
      ),
    );
  }
}
