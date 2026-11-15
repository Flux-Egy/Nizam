import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_gateway.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../settings/presentation/settings_controller.dart';

/// The evening "review your day" notification, which opens the stats and
/// insights screen.
final reviewReminderProvider = Provider<ReviewReminder>(ReviewReminder.new);

class ReviewReminder {
  ReviewReminder(this._ref);

  final Ref _ref;

  static const String payload = '/home/stats';
  static final int _id = stableNotificationId('daily-review');

  Future<void> sync() async {
    final gateway = _ref.read(notificationGatewayProvider);
    await gateway.cancel(_id);
    final settings = _ref.read(settingsProvider);
    if (!settings.dailyReview) return;
    final l10n = _ref.read(l10nProvider);
    await gateway.scheduleDaily(
      id: _id,
      channel: NotificationChannel.review,
      title: l10n.reviewTitle,
      body: l10n.reviewBody,
      minutesOfDay: settings.dailyReviewMinutes,
      payload: payload,
    );
  }
}
