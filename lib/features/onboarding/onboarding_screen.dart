import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_options.dart';
import '../../core/widgets/app_card.dart';
import '../../l10n/l10n.dart';
import '../prayer/data/cities.dart';
import '../prayer/presentation/prayer_providers.dart';
import '../prayer/presentation/prayer_settings_screen.dart';
import '../settings/domain/app_settings.dart';
import '../settings/presentation/about_screen.dart';
import '../settings/presentation/appearance_screen.dart';
import '../settings/presentation/settings_controller.dart';
import 'onboarding.dart';

/// First-run setup: name, city, goals, look. Four short pages, every one
/// optional, so a new user starts with a working app instead of empty
/// screens.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pages = PageController();
  late final TextEditingController _name = TextEditingController(
    text: ref.read(settingsProvider).displayName,
  );
  int _page = 0;
  static const int _count = 4;

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final router = GoRouter.of(context);
    await ref.read(settingsProvider.notifier).setDisplayName(_name.text);
    await ref.read(onboardingDoneProvider.notifier).finish();
    router.go(AppRoutes.home);
  }

  void _next() {
    if (_page == _count - 1) {
      _finish();
      return;
    }
    FocusScope.of(context).unfocus();
    _pages.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: _finish,
                child: Text(l10n.skip),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  _WelcomePage(name: _name),
                  const _PrayerPage(),
                  const _GoalsPage(),
                  const _LookPage(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: Row(
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? scheme.primary
                            : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _next,
                    child: Text(
                      _page == _count - 1 ? l10n.letsStart : l10n.next,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.icon,
    required this.title,
    required this.body,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      children: [
        Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Icon(icon, size: 42, color: scheme.onPrimaryContainer),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        ...children,
      ],
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.name});

  final TextEditingController name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _Page(
      icon: Icons.waving_hand_rounded,
      title: l10n.welcomeTitle,
      body: l10n.welcomeBody,
      children: [
        TextField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person_outline_rounded),
            hintText: l10n.yourNameHint,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.developedBy(AppInfo.developer(context.languageCode)),
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PrayerPage extends ConsumerWidget {
  const _PrayerPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final location = ref.watch(settingsProvider.select((s) => s.prayerLocation));
    return _Page(
      icon: Icons.mosque_rounded,
      title: l10n.onboardingPrayerTitle,
      body: l10n.onboardingPrayerBody,
      children: [
        AppCard(
          onTap: () async {
            final city = await showModalBottomSheet<City>(
              context: context,
              useSafeArea: true,
              useRootNavigator: true,
              isScrollControlled: true,
              builder: (_) => const CityPickerSheet(),
            );
            if (city == null || !context.mounted) return;
            await ref
                .read(settingsProvider.notifier)
                .setPrayerLocation(
                  city.toLocation(context.languageCode),
                  method: city.method,
                );
            await ref.read(prayerControllerProvider).resyncReminders();
          },
          child: Row(
            children: [
              Icon(
                location == null
                    ? Icons.location_city_rounded
                    : Icons.check_circle_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  location?.name ?? l10n.chooseCity,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalsPage extends ConsumerWidget {
  const _GoalsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final s = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);

    Widget row(
      String title,
      IconData icon,
      List<int> values,
      int current,
      String Function(int) label,
      AppSettings Function(AppSettings, int) apply,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(title, style: theme.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in values)
                ChoiceChip(
                  label: Text(v == 0 ? l10n.quranGoalNone : label(v)),
                  selected: current == v,
                  onSelected: (_) => controller.change((s) => apply(s, v)),
                ),
            ],
          ),
        ],
      ),
    );

    return _Page(
      icon: Icons.flag_rounded,
      title: l10n.onboardingGoalsTitle,
      body: l10n.onboardingGoalsBody,
      children: [
        row(
          l10n.quranDailyGoal,
          Icons.menu_book_rounded,
          const [0, 2, 4, 20],
          s.quranDailyPages,
          (v) => '$v',
          (s, v) => s.copyWith(quranDailyPages: v),
        ),
        row(
          l10n.studyDailyGoal,
          Icons.school_rounded,
          const [0, 60, 120, 180],
          s.studyDailyMinutes,
          l10n.minutesShort,
          (s, v) => s.copyWith(studyDailyMinutes: v),
        ),
        row(
          l10n.waterTarget,
          Icons.water_drop_rounded,
          const [0, 6, 8, 10],
          s.waterTargetGlasses,
          l10n.glassesCount,
          (s, v) => s.copyWith(waterTargetGlasses: v),
        ),
        row(
          l10n.activityTarget,
          Icons.directions_run_rounded,
          const [0, 20, 30, 60],
          s.activityTargetMinutes,
          l10n.minutesShort,
          (s, v) => s.copyWith(activityTargetMinutes: v),
        ),
      ],
    );
  }
}

class _LookPage extends ConsumerWidget {
  const _LookPage();

  static const List<AppThemeStyle> _choices = [
    AppThemeStyle.system,
    AppThemeStyle.glass,
    AppThemeStyle.glassLight,
    AppThemeStyle.midnight,
    AppThemeStyle.sand,
    AppThemeStyle.rose,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(settingsProvider.select((s) => s.themeStyle));
    return _Page(
      icon: Icons.palette_rounded,
      title: l10n.onboardingLookTitle,
      body: l10n.onboardingLookBody,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final style in _choices)
              _Swatch(
                style: style,
                label: themeStyleLabel(l10n, style),
                selected: current == style,
                onTap: () =>
                    ref.read(settingsProvider.notifier).setThemeStyle(style),
              ),
          ],
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          icon: const Icon(Icons.notifications_active_outlined),
          label: Text(l10n.enableReminders),
          onPressed: () =>
              ref.read(notificationGatewayProvider).requestPermission(),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.style,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppThemeStyle style;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.build(ThemeConfig(style: style));
    final scheme = theme.colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 96,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : scheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final c in [scheme.primary, scheme.tertiary, scheme.surfaceContainerHigh])
                  Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
