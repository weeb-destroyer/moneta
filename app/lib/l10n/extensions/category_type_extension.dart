import 'package:domain_shared/domain_shared.dart';

import '../generated/app_localizations.dart';

/// Localized labels for [CategoryType] values.
extension CategoryTypeLocalizations on AppLocalizations {
  /// Returns the localized label for [type].
  String categoryTypeLabel(CategoryType type) => switch (type) {
    CategoryType.expense => settings_categoryType_expense,
    CategoryType.income => settings_categoryType_income,
  };
}
