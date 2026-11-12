import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/habits/presentation/habit_providers.dart';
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
      onResume: () => ref.read(todayProvider.notifier).refresh(),
    );
    // Make sure the scheduled reminders match the database. This repairs
    // them after things the app cannot observe, like a time-zone change.
    WidgetsBinding.instance.addPostFrameCallback((_) => _resyncReminders());
  }

  Future<void> _resyncReminders() async {
    try {
      await ref.read(taskControllerProvider).resyncReminders();
      await ref.read(habitControllerProvider).resyncReminders();
    } on Object catch (error) {
      debugPrint('Could not resync reminders: $error');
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

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.appName,
      routerConfig: ref.watch(appRouterProvider),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: AppTheme.modeOf(settings.themeMode),
      // Arabic makes the whole UI right-to-left automatically.
      locale: Locale(settings.languageCode),
      supportedLocales: [
        for (final code in AppSettings.supportedLanguages) Locale(code),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}
