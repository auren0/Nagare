import 'dart:ui';

import '../l10n/app_localizations.dart';

/// Texts for what has no screen (notifications), in the language chosen in the
/// app.
AppLocalizations appStrings(Locale? chosen) {
  final locale = chosen ?? PlatformDispatcher.instance.locale;
  final supported = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );
  return lookupAppLocalizations(Locale(supported ? locale.languageCode : 'en'));
}
