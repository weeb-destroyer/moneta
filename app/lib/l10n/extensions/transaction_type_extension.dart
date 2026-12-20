import 'package:domain_shared/domain_shared.dart';

import '../generated/app_localizations.dart';

/// Localization helpers for [TransactionType] labels.
extension TransactionTypeLocalizationX on AppLocalizations {
  /// Returns the localized label for [type].
  String transactionTypeLabel(TransactionType type) {
    return switch (type) {
      TransactionType.expense => transaction_type_expense,
      TransactionType.income => transaction_type_income,
      TransactionType.transfer => transaction_type_transfer,
    };
  }
}
