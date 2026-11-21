import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../l10n/l10n.dart';

/// The app's author. Shown on the About screen and in the licences page.
abstract final class AppInfo {
  static const String version = '2.2.0';
  static const String developerAr = 'أحمد بدر';
  static const String developerEn = 'Ahmed Badr';
  static const int year = 2026;

  static String developer(String languageCode) =>
      languageCode == 'ar' ? developerAr : developerEn;

  static String get legalese => '© $year $developerEn. All rights reserved.';
}

/// About Nizam: who made it, the version, and what it is built on.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final language = context.languageCode;

    final credits = [
      (Icons.menu_book_rounded, l10n.creditQuran),
      (Icons.translate_rounded, l10n.creditTranslation),
      (Icons.font_download_rounded, l10n.creditFonts),
      (Icons.fitness_center_rounded, l10n.creditExercises),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          FadeSlideIn(
            child: Column(
              children: [
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/branding/icon.png',
                    width: 112,
                    height: 112,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.appName,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  l10n.appTagline,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.versionLabel(AppInfo.version),
                  style: theme.textTheme.labelLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FadeSlideIn(
            index: 1,
            child: AppCard(
              highlighted: true,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primary,
                    child: Icon(Icons.code_rounded, color: scheme.onPrimary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.leadDeveloper,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        Text(
                          AppInfo.developer(language),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          l10n.developerRole,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FadeSlideIn(
            index: 2,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: l10n.aboutPromise,
                    icon: Icons.lock_rounded,
                  ),
                  Text(l10n.aboutPromiseBody),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FadeSlideIn(
            index: 3,
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: l10n.builtWith,
                    icon: Icons.favorite_rounded,
                  ),
                  for (final (icon, text) in credits)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon, size: 20, color: scheme.primary),
                          const SizedBox(width: 10),
                          Expanded(child: Text(text)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            icon: const Icon(Icons.gavel_rounded),
            label: Text(l10n.openSourceLicences),
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l10n.appName,
              applicationVersion: AppInfo.version,
              applicationLegalese: AppInfo.legalese,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${AppInfo.legalese}\n${l10n.madeWithCare}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Adds the licences of bundled content (Quran text, fonts, exercise data)
/// to Flutter's licences page, next to the packages' own.
void registerBundledLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (package, asset) in [
      ('Amiri Quran font', 'assets/fonts/AmiriQuran-OFL.txt'),
      ('Cairo font', 'assets/fonts/Cairo-OFL.txt'),
      ('Tajawal font', 'assets/fonts/Tajawal-OFL.txt'),
      ('IBM Plex Sans Arabic font', 'assets/fonts/IBMPlexSansArabic-OFL.txt'),
    ]) {
      try {
        yield LicenseEntryWithLineBreaks([package], await rootBundle.loadString(asset));
      } on Object {
        // A missing file must not break the licences page.
      }
    }
    yield const LicenseEntryWithLineBreaks(
      ['Tanzil Quran Text'],
      'Tanzil Quran Text (Uthmani, version 1.1), Copyright (C) 2007-2026 '
          'Tanzil Project. License: Creative Commons Attribution 3.0. '
          'Included verbatim; changing it is not allowed. https://tanzil.net',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Saheeh International translation'],
      'English translation by Saheeh International, provided by Tanzil '
          '(https://tanzil.net) for non-commercial use.',
    );
    yield const LicenseEntryWithLineBreaks(
      ['free-exercise-db'],
      'Exercise photos and instructions from free-exercise-db '
          '(https://github.com/yuhonas/free-exercise-db), released into the '
          'public domain under The Unlicense.',
    );
  });
}
