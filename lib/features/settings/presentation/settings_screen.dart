import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/backup/backup_crypto.dart';
import '../../../core/backup/backup_files.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/backup/export_service.dart';
import '../../../core/time/day.dart';
import '../../growth/presentation/growth_providers.dart';
import '../../../core/providers.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import '../../habits/presentation/habit_providers.dart';
import '../../health/presentation/health_providers.dart';
import '../../prayer/presentation/prayer_providers.dart';
import '../../stats/presentation/review_reminder.dart';
import '../../tasks/presentation/task_providers.dart';
import '../domain/app_settings.dart';
import 'about_screen.dart';
import 'appearance_screen.dart';
import 'app_lock.dart';
import 'backup_password.dart';
import 'reminder_health_card.dart';
import 'settings_controller.dart';

/// Whether the system currently lets the app post notifications.
final notificationPermissionProvider = FutureProvider<bool>(
  (ref) => ref.watch(notificationGatewayProvider).hasPermission(),
);

/// Re-registers reminders so a quiet-hours change reaches the ones already
/// scheduled.
Future<void> _resyncAllReminders(WidgetRef ref) async {
  await ref.read(prayerControllerProvider).resyncReminders();
  await ref.read(healthReminderControllerProvider).resync();
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final hasPermission =
        ref.watch(notificationPermissionProvider).value ?? true;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ── Profile ─────────────────────────────────────────────────────
          _Group(
            title: l10n.settingsProfile,
            children: [
              ListTile(
                leading: const Icon(Icons.person_outline_rounded),
                title: Text(l10n.yourName),
                subtitle: Text(
                  settings.displayName.isEmpty
                      ? l10n.yourNameHint
                      : settings.displayName,
                ),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () => _editName(context, ref, settings.displayName),
              ),
            ],
          ),

          // ── Goals ───────────────────────────────────────────────────────
          _Group(
            title: l10n.goalsTitle,
            children: [
              ListTile(
                leading: const Icon(Icons.flag_rounded),
                title: Text(l10n.goalsTitle),
                subtitle: Text(l10n.goalsSubtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.goals),
              ),
            ],
          ),

          // ── Appearance ──────────────────────────────────────────────────
          _Group(
            title: l10n.settingsAppearance,
            children: [
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(l10n.appearanceTitle),
                subtitle: Text(themeStyleLabel(l10n, settings.themeStyle)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.appearance),
              ),
              _Choice<String>(
                icon: Icons.language_rounded,
                title: l10n.language,
                selected: settings.languageCode,
                options: const {'ar': 'العربية', 'en': 'English'},
                onChanged: (code) async {
                  await controller.setLanguage(code);
                  // Reminder texts are written at scheduling time, so
                  // re-create them in the new language.
                  await _resyncReminders(ref);
                },
              ),
            ],
          ),

          // ── Sections ────────────────────────────────────────────────────
          _Group(
            title: l10n.sectionsTitle,
            children: [
              ListTile(
                leading: const Icon(Icons.dashboard_customize_outlined),
                title: Text(l10n.sectionsTitle),
                subtitle: Text(l10n.sectionsSubtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.sections),
              ),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text(l10n.financeSettingsTitle),
                subtitle: Text(l10n.financeSettingsSubtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.financeSettings),
              ),
            ],
          ),

          // ── Notifications ───────────────────────────────────────────────
          _Group(
            title: l10n.settingsNotifications,
            children: [
              ReminderHealthCard(
                onRetry: () => _resyncAllReminders(ref),
              ),
              if (!hasPermission)
                ListTile(
                  leading: Icon(
                    Icons.notifications_off_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(l10n.notificationsBlocked),
                  subtitle: Text(l10n.notificationsBlockedHint),
                  trailing: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    onPressed: () => _requestPermission(ref),
                    child: Text(l10n.enable),
                  ),
                ),
              SwitchListTile(
                secondary: const Icon(Icons.checklist_rounded),
                title: Text(l10n.taskReminders),
                subtitle: Text(l10n.taskRemindersHint),
                value: settings.taskReminders,
                onChanged: (enabled) async {
                  await controller.setTaskReminders(enabled);
                  if (enabled) await _requestPermission(ref);
                  await ref.read(taskControllerProvider).resyncReminders();
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.track_changes_rounded),
                title: Text(l10n.habitReminders),
                subtitle: Text(l10n.habitRemindersHint),
                value: settings.habitReminders,
                onChanged: (enabled) async {
                  await controller.setHabitReminders(enabled);
                  if (enabled) await _requestPermission(ref);
                  await ref.read(habitControllerProvider).resyncReminders();
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.mosque_outlined),
                title: Text(l10n.prayerReminders),
                subtitle: Text(l10n.prayerRemindersHint),
                value: settings.prayerReminders,
                onChanged: (enabled) async {
                  await controller.setPrayerReminders(enabled);
                  if (enabled) await _requestPermission(ref);
                  await ref.read(prayerControllerProvider).resyncReminders();
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.wb_twilight_rounded),
                title: Text(l10n.adhkarReminders),
                subtitle: Text(l10n.adhkarRemindersHint),
                value: settings.adhkarReminders,
                onChanged: (enabled) async {
                  await controller.setAdhkarReminders(enabled);
                  if (enabled) await _requestPermission(ref);
                  await ref.read(prayerControllerProvider).resyncReminders();
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.water_drop_outlined),
                title: Text(l10n.waterReminders),
                subtitle: Text(l10n.waterRemindersHint),
                value: settings.waterReminders,
                onChanged: (enabled) async {
                  await controller.setWaterReminders(enabled);
                  if (enabled) await _requestPermission(ref);
                  await ref.read(healthReminderControllerProvider).resync();
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.bedtime_outlined),
                title: Text(l10n.fajrBedtimeReminder),
                subtitle: Text(l10n.fajrBedtimeReminderHint),
                value: settings.fajrBedtimeReminder,
                onChanged: (enabled) async {
                  await controller.setFajrBedtimeReminder(enabled);
                  if (enabled) await _requestPermission(ref);
                  await ref.read(healthReminderControllerProvider).resync();
                },
              ),
              SwitchListTile(
                key: const Key('wind-down-reminder'),
                secondary: const Icon(Icons.bedtime_outlined),
                title: Text(l10n.windDownTitle),
                subtitle: Text(l10n.windDownSubtitle),
                value: settings.windDownReminder,
                onChanged: (enabled) async {
                  await controller.setWindDown(enabled: enabled);
                  if (enabled) await _requestPermission(ref);
                  await ref.read(healthReminderControllerProvider).resync();
                },
              ),
              ListTile(
                key: const Key('open-wind-down'),
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 72,
                  end: 16,
                ),
                title: Text(l10n.windDownOpen),
                trailing: Text(
                  TimeOfDay(
                    hour: settings.windDownMinutes ~/ 60,
                    minute: settings.windDownMinutes % 60,
                  ).format(context),
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: settings.windDownMinutes ~/ 60,
                      minute: settings.windDownMinutes % 60,
                    ),
                  );
                  if (picked != null) {
                    await controller.setWindDown(
                      minutes: picked.hour * 60 + picked.minute,
                    );
                    await ref.read(healthReminderControllerProvider).resync();
                  }
                },
              ),
              ListTile(
                key: const Key('open-wind-down-screen'),
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 72,
                  end: 16,
                ),
                title: Text(l10n.windDownChecklist),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.windDown),
              ),
              SwitchListTile(
                key: const Key('quick-add-notification'),
                secondary: const Icon(Icons.add_task_rounded),
                title: Text(l10n.quickAddNotifTitle),
                subtitle: Text(l10n.quickAddNotifSubtitle),
                value: settings.quickAddNotification,
                onChanged: (enabled) async {
                  await controller.setQuickAddNotification(enabled);
                  if (enabled) await _requestPermission(ref);
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.do_not_disturb_on_outlined),
                title: Text(l10n.quietHoursTitle),
                subtitle: Text(l10n.quietHoursSubtitle),
                value: settings.quietHours,
                onChanged: (enabled) async {
                  await controller.setQuietHours(enabled: enabled);
                  await _resyncAllReminders(ref);
                },
              ),
              if (settings.quietHours) ...[
                for (final (label, minutes, isStart) in [
                  (l10n.quietHoursFrom, settings.quietStartMinutes, true),
                  (l10n.quietHoursTo, settings.quietEndMinutes, false),
                ])
                  ListTile(
                    key: Key(isStart ? 'quiet-start' : 'quiet-end'),
                    contentPadding: const EdgeInsetsDirectional.only(
                      start: 72,
                      end: 16,
                    ),
                    title: Text(label),
                    trailing: Text(
                      TimeOfDay(
                        hour: minutes ~/ 60,
                        minute: minutes % 60,
                      ).format(context),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: minutes ~/ 60,
                          minute: minutes % 60,
                        ),
                      );
                      if (picked == null) return;
                      final value = picked.hour * 60 + picked.minute;
                      await controller.setQuietHours(
                        startMinutes: isStart ? value : null,
                        endMinutes: isStart ? null : value,
                      );
                      await _resyncAllReminders(ref);
                    },
                  ),
              ],
            ],
          ),

          // ── Worship ─────────────────────────────────────────────────────
          _Group(
            title: l10n.settingsWorship,
            children: [
              ListTile(
                leading: const Icon(Icons.access_time_rounded),
                title: Text(l10n.prayerSettingsTitle),
                subtitle: Text(
                  settings.prayerLocation?.name ?? l10n.noLocationYet,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.prayerSettings),
              ),
            ],
          ),

          // ── Privacy ─────────────────────────────────────────────────────
          _Group(
            title: l10n.settingsPrivacy,
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline_rounded),
                title: Text(l10n.appLockTitle),
                subtitle: Text(
                  ref.watch(appLockProvider).hasPin
                      ? l10n.appLockOn
                      : l10n.appLockOff,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => manageAppLock(context, ref),
              ),
            ],
          ),

          // ── Backup ──────────────────────────────────────────────────────
          _Group(
            title: l10n.settingsBackup,
            children: [
              ListTile(
                leading: const Icon(Icons.ios_share_rounded),
                title: Text(l10n.backupShare),
                subtitle: Text(l10n.backupShareHint),
                onTap: () => _export(context, ref, share: true),
              ),
              ListTile(
                leading: const Icon(Icons.save_alt_rounded),
                title: Text(l10n.backupSave),
                subtitle: Text(l10n.backupSaveHint),
                onTap: () => _export(context, ref, share: false),
              ),
              ListTile(
                key: const Key('backup-protected'),
                leading: const Icon(Icons.enhanced_encryption_outlined),
                title: Text(l10n.backupProtected),
                subtitle: Text(l10n.backupProtectedHint),
                onTap: () => _exportProtected(context, ref),
              ),
              ListTile(
                key: const Key('export-csv'),
                leading: const Icon(Icons.table_chart_outlined),
                title: Text(l10n.exportCsv),
                subtitle: Text(l10n.exportCsvHint),
                onTap: () => _exportCsv(context, ref),
              ),
              ListTile(
                key: const Key('export-pdf'),
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: Text(l10n.exportPdf),
                subtitle: Text(l10n.exportPdfHint),
                onTap: () => _exportPdf(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.settings_backup_restore_rounded),
                title: Text(l10n.backupRestore),
                subtitle: Text(l10n.backupRestoreHint),
                onTap: () => _restore(context, ref),
              ),
            ],
          ),

          // ── About ───────────────────────────────────────────────────────
          _Group(
            title: l10n.settingsAbout,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: Text(l10n.appName),
                subtitle: Text(
                  l10n.developedBy(AppInfo.developer(context.languageCode)),
                ),
                trailing: Text(l10n.versionLabel(AppInfo.version)),
                onTap: () => context.push(AppRoutes.about),
              ),
              ListTile(
                leading: const Icon(Icons.cloud_off_rounded),
                title: Text(l10n.offlineFirst),
                subtitle: Text(l10n.offlineFirstHint),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _requestPermission(WidgetRef ref) async {
    await ref.read(notificationGatewayProvider).requestPermission();
    ref.invalidate(notificationPermissionProvider);
  }

  Future<void> _resyncReminders(WidgetRef ref) async {
    await ref.read(taskControllerProvider).resyncReminders();
    await ref.read(habitControllerProvider).resyncReminders();
    await ref.read(prayerControllerProvider).resyncReminders();
    await ref.read(reviewReminderProvider).sync();
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.yourName),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: l10n.yourNameHint),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (name != null) {
      await ref.read(settingsProvider.notifier).setDisplayName(name);
    }
  }

  Future<void> _export(
    BuildContext context,
    WidgetRef ref, {
    required bool share,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final now = ref.read(clockProvider)();
      final json = await ref
          .read(backupServiceProvider)
          .exportJson(settings: ref.read(settingsProvider).toJson(), now: now);
      if (share) {
        await BackupFiles.share(json, now);
      } else if (await BackupFiles.saveToDevice(json, now)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.backupSaved)));
      }
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.genericError}\n$error')),
      );
    }
  }

  /// The same backup, sealed under a password the user chooses.
  Future<void> _exportProtected(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final password = await askNewBackupPassword(context);
    if (password == null) return;
    try {
      final now = ref.read(clockProvider)();
      final json = await ref
          .read(backupServiceProvider)
          .exportJson(settings: ref.read(settingsProvider).toJson(), now: now);
      final sealed = await BackupCrypto.seal(json, password: password);
      await BackupFiles.share(sealed, now);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.genericError}\n$error')),
      );
    }
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final files = await ref.read(exportServiceProvider).csvFiles();
      if (files.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportNothing)));
        return;
      }
      await BackupFiles.shareFiles({
        for (final MapEntry(:key, :value) in files.entries)
          key: utf8.encode(value),
      }, 'text/csv');
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.genericError}\n$error')),
      );
    }
  }

  Future<void> _exportPdf(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final now = ref.read(clockProvider)();
      final from = DateTime(now.year, now.month, now.day - 29);
      final to = DateTime(now.year, now.month, now.day);
      final totals = await ref
          .read(growthRepositoryProvider)
          .period(
            from: dayKey(from),
            to: dayKey(to),
            fromUtc: from.toUtc(),
            toUtc: DateTime(to.year, to.month, to.day, 23, 59, 59).toUtc(),
          );
      final fmt = DateFormat.yMMMd(l10n.localeName);
      String avg(double? v) => v == null ? '-' : v.toStringAsFixed(1);
      final bytes = await ExportService.buildPdf(
        title: l10n.pdfTitle,
        subtitle: '${fmt.format(from)} - ${fmt.format(to)}',
        rows: [
          (l10n.pdfPrayers, '${totals.prayersPrayed}'),
          (l10n.pdfQuran, '${totals.quranPages}'),
          (l10n.pdfStudy, '${totals.studyMinutes}'),
          (l10n.pdfWorkouts, '${totals.workouts}'),
          (l10n.pdfHabits, '${totals.habitCheckIns}'),
          (l10n.pdfTasks, '${totals.tasksDone}'),
          (l10n.pdfSleep, avg(totals.sleepHours)),
          (l10n.pdfMood, avg(totals.mood)),
          (l10n.pdfWater, '${totals.waterGlasses}'),
        ],
        font: await rootBundle.load(
          'assets/fonts/IBMPlexSansArabic-Regular.ttf',
        ),
        rtl: l10n.localeName == 'ar',
      );
      await BackupFiles.shareFiles({
        'nizam-report-${dayKey(to)}.pdf': bytes,
      }, 'application/pdf');
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.genericError}\n$error')),
      );
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    // Restoring replaces everything, so ask first.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: Text(l10n.restoreConfirmTitle),
        content: Text(l10n.restoreConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.chooseFile),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;

    try {
      var json = await BackupFiles.pick();
      if (json == null || !context.mounted) return;
      if (BackupCrypto.isProtected(json)) {
        final unlocked = await _unlock(context, json);
        if (unlocked == null) return;
        json = unlocked;
      }
      final result = await ref.read(backupServiceProvider).restoreJson(json);
      if (result.settings.isNotEmpty) {
        await ref
            .read(settingsProvider.notifier)
            .replace(AppSettings.fromJson(result.settings));
      }
      await _resyncReminders(ref);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.restoreDone(result.rowCount))),
      );
    } on BackupException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (error.error) {
            BackupError.invalidFile => l10n.restoreInvalidFile,
            BackupError.newerVersion => l10n.restoreNewerVersion,
          }),
        ),
      );
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('${l10n.genericError}\n$error')),
      );
    }
  }

  /// Asks for the password until it opens the file, or the user gives up.
  ///
  /// A wrong password keeps the dialog open with the reason under the field:
  /// closing it on every attempt would throw away the file they just picked.
  Future<String?> _unlock(BuildContext context, String sealed) async {
    final l10n = context.l10n;
    String? error;
    while (true) {
      if (!context.mounted) return null;
      final password = await askBackupPassword(context, error: error);
      if (password == null) return null;
      try {
        return await BackupCrypto.open(sealed, password: password);
      } on BackupCryptoException catch (e) {
        error = e.error == BackupCryptoError.wrongPassword
            ? l10n.restoreWrongPassword
            : l10n.restoreInvalidFile;
      }
    }
  }
}

/// A titled card of settings rows.
class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

/// A settings row with a segmented choice underneath its title.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.selected,
    required this.options,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final T selected;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(width: 16),
              Text(title, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
          const SizedBox(height: 10),
          SegmentedButton<T>(
            showSelectedIcon: false,
            segments: [
              for (final entry in options.entries)
                ButtonSegment(value: entry.key, label: Text(entry.value)),
            ],
            selected: {selected},
            onSelectionChanged: (value) => onChanged(value.first),
          ),
        ],
      ),
    );
  }
}
