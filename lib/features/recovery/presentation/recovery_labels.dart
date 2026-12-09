import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../domain/recovery.dart';

/// Arabic and English labels for the values stored in the log.
///
/// Built-in replacement actions and checklist steps are stored as keys
/// (`action_water`, `step_grayscale`) so the same row reads correctly in both
/// languages; everything the user writes himself is shown as written.
String triggerLabel(AppLocalizations l10n, RecoveryTrigger trigger) =>
    switch (trigger) {
      RecoveryTrigger.alone => l10n.recoveryTriggerAlone,
      RecoveryTrigger.bored => l10n.recoveryTriggerBored,
      RecoveryTrigger.stressed => l10n.recoveryTriggerStressed,
      RecoveryTrigger.lateNight => l10n.recoveryTriggerLateNight,
      RecoveryTrigger.phoneInBed => l10n.recoveryTriggerPhoneInBed,
      RecoveryTrigger.images => l10n.recoveryTriggerImages,
      RecoveryTrigger.socialMedia => l10n.recoveryTriggerSocialMedia,
      RecoveryTrigger.tired => l10n.recoveryTriggerTired,
      RecoveryTrigger.other => l10n.recoveryTriggerOther,
    };

String intensityLabel(AppLocalizations l10n, RecoveryIntensity intensity) =>
    switch (intensity) {
      RecoveryIntensity.light => l10n.recoveryIntensityLight,
      RecoveryIntensity.medium => l10n.recoveryIntensityMedium,
      RecoveryIntensity.strong => l10n.recoveryIntensityStrong,
    };

String actionLabel(AppLocalizations l10n, String label) => switch (label) {
  'action_water' => l10n.recoveryActionWater,
  'action_leave' => l10n.recoveryActionLeave,
  'action_pushups' => l10n.recoveryActionPushups,
  'action_wudu' => l10n.recoveryActionWudu,
  'action_walk' => l10n.recoveryActionWalk,
  'action_shower' => l10n.recoveryActionShower,
  'action_write' => l10n.recoveryActionWrite,
  'action_call' => l10n.recoveryActionCall,
  _ => label,
};

String stepLabel(AppLocalizations l10n, String key) => switch (key) {
  'step_app_timers' => l10n.recoveryStepAppTimers,
  'step_block_sites' => l10n.recoveryStepBlockSites,
  'step_grayscale' => l10n.recoveryStepGrayscale,
  'step_phone_out' => l10n.recoveryStepPhoneOut,
  'step_safe_search' => l10n.recoveryStepSafeSearch,
  'step_clean_feed' => l10n.recoveryStepCleanFeed,
  'step_tell_someone' => l10n.recoveryStepTellSomeone,
  _ => key,
};

/// `11 م` / `11 PM`, using the app's language.
String hourLabel(AppLocalizations l10n, int hour) =>
    DateFormat('h a', l10n.localeName).format(DateTime(2026, 1, 1, hour));

/// The time of a logged moment, e.g. `11:40 م`.
String timeLabel(AppLocalizations l10n, DateTime at) =>
    DateFormat.jm(l10n.localeName).format(at);
