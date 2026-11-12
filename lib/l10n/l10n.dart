import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/presentation/settings_controller.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Shorthand: `context.l10n.someText`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// `ar` or `en` – used to format dates in the app's language.
  String get languageCode => Localizations.localeOf(this).languageCode;
}

/// Localised strings for code that has no [BuildContext], such as the
/// reminder schedulers that write notification texts.
final l10nProvider = Provider<AppLocalizations>((ref) {
  final language = ref.watch(settingsProvider.select((s) => s.languageCode));
  return lookupAppLocalizations(Locale(language));
});
