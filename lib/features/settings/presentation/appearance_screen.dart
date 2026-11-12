import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/system_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/nizam_theme.dart';
import '../../../core/theme/page_background.dart';
import '../../../core/theme/theme_options.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/l10n.dart';
import 'settings_controller.dart';

/// Display name of each theme.
String themeStyleLabel(AppLocalizations l10n, AppThemeStyle style) =>
    switch (style) {
      AppThemeStyle.system => l10n.themeAuto,
      AppThemeStyle.classicLight => l10n.themeClassicLight,
      AppThemeStyle.classicDark => l10n.themeClassicDark,
      AppThemeStyle.glass => l10n.themeGlass,
      AppThemeStyle.midnight => l10n.themeMidnight,
      AppThemeStyle.sand => l10n.themeSand,
      AppThemeStyle.ocean => l10n.themeOcean,
    };

/// Theme, accent colour and font. Every choice is applied to the whole app
/// the moment it is tapped, so the screen is its own live preview.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final config = ref.watch(themeConfigProvider);
    final controller = ref.read(settingsProvider.notifier);
    final wallpaper = ref.watch(wallpaperAccentProvider).value;
    final platformBrightness = MediaQuery.platformBrightnessOf(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appearanceTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ── Theme ───────────────────────────────────────────────────────
          _Heading(l10n.theme),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.98,
            children: [
              for (final style in AppTheme.pickerOrder)
                _ThemeTile(
                  label: themeStyleLabel(l10n, style),
                  selected: settings.themeStyle == style,
                  // The preview uses the user's accent and font, so it shows
                  // exactly what tapping it will give.
                  theme: AppTheme.build(
                    ThemeConfig(
                      style: style,
                      accent: config.accent,
                      font: config.font,
                      reduceBlur: config.reduceBlur,
                    ),
                    platformBrightness: platformBrightness,
                  ),
                  onTap: () => controller.setThemeStyle(style),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Accent ──────────────────────────────────────────────────────
          _Heading(l10n.accentColor),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _AccentDot(
                      tooltip: l10n.accentDefault,
                      color: Color(
                        AppTheme.defaultAccents[settings.themeStyle]!,
                      ),
                      icon: Icons.auto_awesome_rounded,
                      selected:
                          settings.accent == null &&
                          !settings.useWallpaperColors,
                      onTap: () => controller.setAccent(null),
                    ),
                    for (final argb in accentChoices)
                      _AccentDot(
                        color: Color(argb),
                        selected:
                            settings.accent == argb &&
                            !settings.useWallpaperColors,
                        onTap: () => controller.setAccent(argb),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.wallpaper_rounded),
                  title: Text(l10n.accentWallpaper),
                  subtitle: Text(
                    wallpaper == null
                        ? l10n.accentWallpaperUnavailable
                        : l10n.accentWallpaperHint,
                  ),
                  value: settings.useWallpaperColors && wallpaper != null,
                  // Android 11 and older have no wallpaper colours to use.
                  onChanged: wallpaper == null
                      ? null
                      : controller.setUseWallpaperColors,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Font ────────────────────────────────────────────────────────
          _Heading(l10n.font),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final font in AppFont.values)
                  _FontTile(
                    font: font,
                    sample: l10n.fontSample,
                    selected: settings.font == font,
                    onTap: () => controller.setFont(font),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Performance ─────────────────────────────────────────────────
          _Heading(l10n.performance),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SwitchListTile(
              secondary: const Icon(Icons.blur_off_rounded),
              title: Text(l10n.reduceBlur),
              subtitle: Text(l10n.reduceBlurHint),
              value: settings.reduceBlur,
              onChanged: controller.setReduceBlur,
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// A miniature of the app drawn in [theme]: its background, a card, a line
/// of text and the accent colour.
class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.label,
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final ThemeData theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outer = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? outer.primary : outer.outlineVariant,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            // Everything below is drawn with the previewed theme, not the
            // one currently in use.
            child: Theme(
              data: theme,
              child: PageBackground(child: _ThemeSample(label, selected)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeSample extends StatelessWidget {
  const _ThemeSample(this.label, this.selected);

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: scheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.previewTask,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    l10n.previewDetail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: 0.6,
                      minHeight: 6,
                      color: scheme.primary,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.color,
    required this.selected,
    required this.onTap,
    this.icon,
    this.tooltip,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  /// Shown inside the dot when it is not selected (marks the "default" dot).
  final IconData? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = context.colors.onFill(color);
    final dot = InkResponse(
      onTap: onTap,
      radius: 24,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? scheme.onSurface : color,
            width: 2.5,
          ),
        ),
        child: selected
            ? Icon(Icons.check_rounded, size: 20, color: ink)
            : icon == null
            ? null
            : Icon(icon, size: 18, color: ink),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: tooltip == null ? dot : Tooltip(message: tooltip, child: dot),
    );
  }
}

class _FontTile extends StatelessWidget {
  const _FontTile({
    required this.font,
    required this.sample,
    required this.selected,
    required this.onTap,
  });

  final AppFont font;
  final String sample;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListTile(
      onTap: onTap,
      selected: selected,
      title: Text(
        font.family,
        style: TextStyle(fontFamily: font.family, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(sample, style: TextStyle(fontFamily: font.family)),
      trailing: Icon(
        selected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_off_rounded,
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
      ),
    );
  }
}
