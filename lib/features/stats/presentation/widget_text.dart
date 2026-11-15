import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../home/presentation/home_providers.dart';
import '../../prayer/presentation/prayer_labels.dart';
import '../../prayer/presentation/prayer_providers.dart';

/// What the home-screen widget shows: the next prayer (or the app name
/// without a location) and today's score.
final widgetTextProvider = Provider<({String title, String subtitle})>((ref) {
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
  return (title: title, subtitle: subtitle);
});
