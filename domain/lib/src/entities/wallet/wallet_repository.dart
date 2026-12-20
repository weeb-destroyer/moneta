part of 'wallet.dart';

/// Contract for reading wallets belonging to a ledger.
abstract class WalletRepository extends BaseRepository<WalletFailure> {
  /// Returns active wallets for [ledgerId] ordered by display priority.
  TaskEither<WalletFailure, List<Wallet>> getByLedgerId(String ledgerId);
}
