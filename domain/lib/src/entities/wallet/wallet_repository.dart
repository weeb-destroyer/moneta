part of 'wallet.dart';

/// Contract for reading, creating, updating, and deleting user-owned wallets.
abstract class WalletRepository extends BaseRepository<WalletFailure> {
  /// Returns all active wallets owned by the signed-in user ordered by display priority.
  TaskEither<WalletFailure, List<Wallet>> getAll();

  /// Creates a new wallet for the signed-in user.
  TaskEither<WalletFailure, Wallet> create({
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
    int? sortOrder,
  });

  /// Updates an existing wallet identified by [id].
  TaskEither<WalletFailure, Wallet> update({
    required String id,
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
  });

  /// Permanently deletes an unused wallet identified by [id].
  TaskEither<WalletFailure, Unit> delete(String id);
}
