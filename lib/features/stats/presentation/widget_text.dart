import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../home/presentation/home_providers.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/task_providers.dart';

/// What the home-screen widget shows: the next prayer (or the app name
/// without a location) and today's score.
final widgetTextProvider =
    Provider<({String title, String subtitle, String tasks})>((ref) {
  final l10n = ref.watch(l10nProvider);
  final next = ref.watch(nextPrayerProvider);
  final score = ref.watch(lifeScoreProvider);
  final title = next == null
      ? l10n.appName
      : '${prayerName(l10n, next.prayer, next.time)} · '
            '${DateFormat.jm(l10n.localeName).format(next.time)}';
  final subtitle = score.isEmpty
      ? l10n.scoreEmpty
      : '${l10n.lifeScoreTitle}: ${score.percent}%';
  final open = ref.watch(todayTasksProvider).value ?? const <Task>[];
  final tasks = open.isEmpty
      ? l10n.widgetNoTasks
      : open.take(3).map((t) => '• ${t.title}').join('\n');
  return (title: title, subtitle: subtitle, tasks: tasks);
});
