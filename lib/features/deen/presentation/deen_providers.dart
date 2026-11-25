import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../data/fasting_reminder_scheduler.dart';

final fastingReminderSchedulerProvider = Provider<FastingReminderScheduler>(
  (ref) => FastingReminderScheduler(
    ref.watch(notificationGatewayProvider),
    l10n: () => ref.read(l10nProvider),
  ),
);
