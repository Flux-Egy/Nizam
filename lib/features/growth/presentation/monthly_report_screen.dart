import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../l10n/l10n.dart';
import '../../prayer/presentation/prayer_labels.dart';
import 'report_providers.dart';

/// "Your best version": one month against the month before.
class MonthlyReportScreen extends ConsumerStatefulWidget {
  const MonthlyReportScreen({super.key});

  @override
  ConsumerState<MonthlyReportScreen> createState() =>
      _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends ConsumerState<MonthlyReportScreen> {
  /// Months back from the current one.
  int _back = 0;

  /// Captures the report body for the share-as-image action.
  final _captureKey = GlobalKey();
  bool _sharing = false;

  /// Renders the report to a PNG and hands it to the share sheet.
  Future<void> _shareAsImage(String monthLabel) async {
    if (_sharing) return;
    _sharing = true;
    try {
      final boundary =
          _captureKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.5);
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!
          .buffer
          .asUint8List();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/nizam-report.png');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: monthLabel),
      );
    } finally {
      _sharing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final month = DateTime(today.year, today.month - _back);
    final report = ref.watch(monthReportProvider(month));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportTitle),
        actions: [
          IconButton(
            tooltip: l10n.reportShareImage,
            icon: const Icon(Icons.share_rounded),
            onPressed: () =>
                _shareAsImage(DateFormat.yMMMM(l10n.localeName).format(month)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.previousMonth,
                  onPressed: () => setState(() => _back++),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      DateFormat.yMMMM(l10n.localeName).format(month),
                      key: ValueKey(month),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.nextMonth,
                  onPressed: _back == 0 ? null : () => setState(() => _back--),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: RepaintBoundary(
              key: _captureKey,
              child: ColoredBox(
                color: theme.scaffoldBackgroundColor,
                child: AsyncView<MonthReport>(
                  value: report,
                  data: (r) => _ReportBody(report: r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = report.current;
    final p = report.previous;
    int pct(int part, int whole) =>
        whole == 0 ? 0 : (part * 100 / whole).round();
    String hours(int minutes) =>
        remainingLabel(l10n, Duration(minutes: minutes));

    // (label, icon, this month, last month, higher is better, formatted)
    final rows = <(String, IconData, num, num, String)>[
      if (c.prayersLogged > 0 || p.prayersLogged > 0)
        (
          l10n.reportPrayersOnTime,
          Icons.mosque_rounded,
          pct(c.prayersOnTime, c.prayersLogged),
          pct(p.prayersOnTime, p.prayersLogged),
          '${pct(c.prayersOnTime, c.prayersLogged)}%',
        ),
      (
        l10n.reportQuranPages,
        Icons.menu_book_rounded,
        c.quranPages,
        p.quranPages,
        '${c.quranPages}',
      ),
      (
        l10n.reportStudy,
        Icons.school_rounded,
        c.studyMinutes,
        p.studyMinutes,
        hours(c.studyMinutes),
      ),
      (
        l10n.reportWorkouts,
        Icons.fitness_center_rounded,
        c.workouts,
        p.workouts,
        '${c.workouts}',
      ),
      (
        l10n.reportHabits,
        Icons.track_changes_rounded,
        c.habitCheckIns,
        p.habitCheckIns,
        '${c.habitCheckIns}',
      ),
      (
        l10n.reportTasks,
        Icons.task_alt_rounded,
        c.tasksDone,
        p.tasksDone,
        '${c.tasksDone}',
      ),
      if (c.sleepHours != null)
        (
          l10n.reportSleep,
          Icons.bedtime_rounded,
          c.sleepHours!,
          p.sleepHours ?? 0,
          c.sleepHours!.toStringAsFixed(1),
        ),
      if (c.mood != null)
        (
          l10n.mood,
          Icons.mood_rounded,
          c.mood!,
          p.mood ?? 0,
          '${c.mood!.toStringAsFixed(1)}/5',
        ),
    ];
    final better = rows.where((r) => r.$3 > r.$4).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        AppCard(
          highlighted: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.reportHeadline(better, rows.length),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              if (report.averageScore != null)
                Text(
                  l10n.reportScore(
                    report.averageScore!,
                    report.previousAverageScore ?? 0,
                  ),
                ),
              if (report.bestDay != null)
                Text(
                  l10n.reportBestDay(
                    DateFormat.MMMEd(l10n.localeName)
                        .format(report.bestDay!.$1),
                    report.bestDay!.$2,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final (label, icon, now, before, text) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(icon, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(label)),
                      Text(
                        text,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        now > before
                            ? Icons.trending_up_rounded
                            : now < before
                            ? Icons.trending_down_rounded
                            : Icons.trending_flat_rounded,
                        color: now > before
                            ? context.colors.success
                            : now < before
                            ? theme.colorScheme.error
                            : theme.colorScheme.outline,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.reportHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
