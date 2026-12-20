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
