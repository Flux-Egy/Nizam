import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/platform/home_widget.dart';
import 'core/platform/system_colors.dart';
import 'core/providers.dart';
import 'core/time/day.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_options.dart';
import 'features/deen/presentation/deen_providers.dart';
import 'features/habits/presentation/habit_providers.dart';
import 'features/study/presentation/study_providers.dart';
import 'features/health/presentation/health_providers.dart';
import 'features/home/presentation/home_providers.dart';
import 'features/prayer/presentation/prayer_providers.dart';
import 'features/recovery/presentation/recovery_providers.dart';
import 'features/stats/presentation/review_reminder.dart';
import 'features/stats/presentation/stats_providers.dart';
import 'features/stats/presentation/widget_text.dart';
import 'features/settings/domain/app_settings.dart';
import 'features/settings/presentation/app_lock.dart';
import 'features/settings/presentation/settings_controller.dart';
import 'features/tasks/presentation/task_providers.dart';
import 'l10n/l10n.dart';

/// The root widget: theme, language, navigation and app-level housekeeping.
class NizamApp extends ConsumerStatefulWidget {
  const NizamApp({super.key});

  @override
  ConsumerState<NizamApp> createState() => _NizamAppState();
}

class _NizamAppState extends ConsumerState<NizamApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The date may have changed while the app sat in the background.
    _lifecycle = AppLifecycleListener(
      onPause: () => ref.read(appLockProvider.notifier).lock(),
      onResume: () {
        ref.read(todayProvider.notifier).refresh();
        ref.read(prayerNowProvider.notifier).refresh();
        // Prayer alerts are scheduled a week ahead; roll the window on, but
        // not on every glance at the app.
        final now = ref.read(clockProvider)();
        final last = _lastPrayerSync;
        if (last == null ||
            !isSameDay(last, now) ||
            now.difference(last) > const Duration(hours: 3)) {
          _resyncPrayerReminders();
        }
        // Fresh steps and watch data, at most every 15 minutes.
        _syncHealth();
        // The wallpaper (and so the "Material You" accent) may have changed.
        ref.invalidate(wallpaperAccentProvider);
      },
    );
    // Make sure the scheduled reminders match the database. This repairs
    // them after things the app cannot observe, like a time-zone change.
    // It waits until the first screens have drawn, so opening the app stays
    // smooth.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startupSync = Timer(const Duration(seconds: 3), _resyncReminders);
    });

    // Remember each day's score for the stats screen.
    ref.listenManual(lifeScoreProvider, (_, score) {
      if (score.isEmpty) return;
      ref
          .read(scoreHistoryProvider.notifier)
          .record(ref.read(todayProvider), score.percent);
    }, fireImmediately: true);
    // Keep the home-screen widget current.
    ref.listenManual(widgetTextProvider, (previous, next) {
      if (previous == next) return;
      HomeWidget.update(
        title: next.title,
        subtitle: next.subtitle,
        tasks: next.tasks,
      );
    }, fireImmediately: true);
  }

  Timer? _startupSync;
  DateTime? _lastPrayerSync;

  /// Rebuilding every task and habit reminder is the heaviest thing the app
  /// does (the notification plugin rewrites its stored list on each one),
  /// so it happens once a day, not on every launch. Saving a task or habit
  /// still updates its own reminder straight away.
  Future<void> _resyncReminders() async {
    if (!mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    const key = 'reminders_full_sync_day';
    final today = dayKey(ref.read(todayProvider));
    if (prefs.getString(key) != today) {
      try {
        await ref.read(taskControllerProvider).resyncReminders();
        await ref.read(habitControllerProvider).resyncReminders();
        await ref.read(reviewReminderProvider).sync();
        await ref
            .read(fastingReminderSchedulerProvider)
            .resync(ref.read(settingsProvider), ref.read(clockProvider)());
        await resyncStudyReminders(ref);
        // The risky-hour nudge moves with his own log, so it is rebuilt
        // here too instead of only when the switch is touched.
        await ref.read(recoveryReminderControllerProvider).resync();
        await prefs.setString(key, today);
      } on Object catch (error) {
        debugPrint('Could not resync reminders: $error');
      }
    }
    await _resyncPrayerReminders();
    await _syncHealth();
  }

  DateTime? _lastHealthSync;

  /// Steps and smartwatch data from Health Connect or the step sensor.
  Future<void> _syncHealth() async {
    if (!mounted) return;
    final now = ref.read(clockProvider)();
    final last = _lastHealthSync;
    if (last != null && now.difference(last) < const Duration(minutes: 15)) {
      return;
    }
    _lastHealthSync = now;
    try {
      await ref.read(stepSourceActionsProvider).syncNow();
    } on Object catch (error) {
      debugPrint('Could not sync health data: $error');
    }
  }

  Future<void> _resyncPrayerReminders() async {
    if (!mounted) return;
    _lastPrayerSync = ref.read(clockProvider)();
    try {
      await ref.read(prayerControllerProvider).resyncReminders();
    } on Object catch (error) {
      debugPrint('Could not resync prayer reminders: $error');
    }
  }

  @override
  void dispose() {
    _startupSync?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final config = ref.watch(themeConfigProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.appName,
      routerConfig: ref.watch(appRouterProvider),
      // Only the "system" style has separate light and dark versions; every
      // other style returns the same theme for both.
      theme: AppTheme.build(config),
      darkTheme: AppTheme.build(config, platformBrightness: Brightness.dark),
      themeMode: config.style == AppThemeStyle.system
          ? ThemeMode.system
          : ThemeMode.light,
      // Switching themes fades from one to the other instead of snapping.
      themeAnimationDuration: const Duration(milliseconds: 450),
      themeAnimationCurve: Curves.easeInOutCubic,
      // Arabic makes the whole UI right-to-left automatically.
      locale: Locale(settings.languageCode),
      supportedLocales: [
        for (final code in AppSettings.supportedLanguages) Locale(code),
      ],
      // Text size and "reduce motion" from the appearance settings, on top
      // of the phone's own accessibility settings.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final scale =
            media.textScaler.scale(1) * settings.textScalePercent / 100;
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(scale.clamp(0.8, 2.0)),
            disableAnimations: media.disableAnimations || settings.reduceMotion,
          ),
          // The app-lock gate covers everything, router included.
          child: Consumer(
            builder: (context, ref, _) => ref.watch(appLockProvider).isOpen
                ? child!
                : const AppLockScreen(),
          ),
        );
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
