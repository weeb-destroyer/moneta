import 'package:domain_shared/domain_shared.dart';

import '../generated/app_localizations.dart';

/// Localized labels for device language preferences.
extension LanguageLocalizations on AppLocalizations {
  /// Returns the display label for [language], including the device default.
  String languageLabel(Language language) => switch (language) {
    Language.system => language_system,
    Language.vietnamese => language_vietnamese,
    Language.english => language_english,
  };
}
