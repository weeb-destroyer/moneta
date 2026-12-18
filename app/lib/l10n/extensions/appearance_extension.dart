import 'package:domain_shared/domain_shared.dart';
import '../generated/app_localizations.dart';

/// Localized labels for interface appearance preferences.
extension AppearanceLocalizations on AppLocalizations {
  /// Returns the label for [appearance].
  String appearanceLabel(AppAppearance appearance) => switch (appearance) {
    AppAppearance.system => appearance_system,
    AppAppearance.light => appearance_light,
    AppAppearance.dark => appearance_dark,
  };
}
