import 'package:domain_shared/domain_shared.dart';

import '../generated/app_localizations.dart';

/// Localization helpers for [DebtDirection] and [DebtStatus] labels.
extension DebtLocalizationX on AppLocalizations {
  /// Returns the localized label for [direction].
  String debtDirectionLabel(DebtDirection direction) {
    return switch (direction) {
      DebtDirection.receivable => loans_direction_receivable,
      DebtDirection.payable => loans_direction_payable,
    };
  }

  /// Returns the localized label for [status].
  String debtStatusLabel(DebtStatus status) {
    return switch (status) {
      DebtStatus.open => loans_status_open,
      DebtStatus.partial => loans_status_partial,
      DebtStatus.settled => loans_status_settled,
    };
  }
}
