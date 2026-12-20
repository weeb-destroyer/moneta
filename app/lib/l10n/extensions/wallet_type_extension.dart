import 'package:domain_shared/domain_shared.dart';

import '../generated/app_localizations.dart';

/// Localized labels for [WalletType] values.
extension WalletTypeLocalizations on AppLocalizations {
  /// Returns the localized label for [type].
  String walletTypeLabel(WalletType type) => switch (type) {
    WalletType.cash => settings_walletType_cash,
    WalletType.bank => settings_walletType_bank,
    WalletType.eWallet => settings_walletType_eWallet,
    WalletType.creditCard => settings_walletType_creditCard,
    WalletType.savings => settings_walletType_savings,
  };
}
