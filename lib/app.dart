import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/platform/home_widget.dart';
import 'core/platform/system_colors.dart';
import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_options.dart';
import 'features/habits/presentation/habit_providers.dart';
import 'features/home/presentation/home_providers.dart';
import 'features/prayer/presentation/prayer_providers.dart';
import 'features/stats/presentation/review_reminder.dart';
import 'features/stats/presentation/stats_providers.dart';
import 'features/stats/presentation/widget_text.dart';
import 'features/settings/domain/app_settings.dart';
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
      onResume: () {
        ref.read(todayProvider.notifier).refresh();
        ref.read(prayerNowProvider.notifier).refresh();
        // Prayer alerts are scheduled a week ahead; roll the window on.
        _resyncPrayerReminders();
        // The wallpaper (and so the "Material You" accent) may have changed.
        ref.invalidate(wallpaperAccentProvider);
      },
    );
    // Make sure the scheduled reminders match the database. This repairs
    // them after things the app cannot observe, like a time-zone change.
    WidgetsBinding.instance.addPostFrameCallback((_) => _resyncReminders());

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
      HomeWidget.update(title: next.title, subtitle: next.subtitle);
    }, fireImmediately: true);
  }

  Future<void> _resyncReminders() async {
    try {
      await ref.read(taskControllerProvider).resyncReminders();
      await ref.read(habitControllerProvider).resyncReminders();
    } on Object catch (error) {
      debugPrint('Could not resync reminders: $error');
    }
    await _resyncPrayerReminders();
    try {
      await ref.read(reviewReminderProvider).sync();
    } on Object catch (error) {
      debugPrint('Could not schedule the daily review: $error');
    }
  }

  Future<void> _resyncPrayerReminders() async {
    try {
      await ref.read(prayerControllerProvider).resyncReminders();
    } on Object catch (error) {
      debugPrint('Could not resync prayer reminders: $error');
    }
  }

  @override
  void dispose() {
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
        final scale = media.textScaler.scale(1) * settings.textScalePercent / 100;
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(scale.clamp(0.8, 2.0)),
            disableAnimations: media.disableAnimations || settings.reduceMotion,
          ),
          child: child!,
        );
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
