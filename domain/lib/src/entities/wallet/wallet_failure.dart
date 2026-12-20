part of 'wallet.dart';

/// Base failure type for wallet operations.
abstract class WalletFailure extends BaseFailure {
  /// Creates a wallet failure with a stable [code] and category [type].
  const WalletFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected wallet operation failure.
final class WalletDefaultFailure extends WalletFailure {
  /// Creates a default wallet failure.
  const WalletDefaultFailure({super.type, super.debugMessage}) : super('WALLET_DEFAULT_FAILURE');
}

/// Failure emitted when attempting to change the currency of a wallet that already has transactions.
final class WalletCurrencyLockedFailure extends WalletFailure {
  /// Stable failure code reported when wallet currency updates are rejected.
  static const failureCode = 'WALLET_CURRENCY_LOCKED';

  /// Creates a currency-locked wallet failure.
  const WalletCurrencyLockedFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when attempting to delete a wallet that already has transactions.
final class WalletInUseFailure extends WalletFailure {
  /// Stable failure code reported when deleting a wallet referenced by transactions.
  static const failureCode = 'WALLET_IN_USE';

  /// Creates an in-use wallet failure.
  const WalletInUseFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}
