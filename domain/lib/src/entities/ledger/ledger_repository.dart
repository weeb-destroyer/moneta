part of 'ledger.dart';

/// Contract for reading, creating, updating, duplicating, and bootstrapping the signed-in user's ledgers.
abstract class LedgerRepository extends BaseRepository<LedgerFailure> {
  /// Ensures the signed-in user has at least one personal ledger, returning its identifier.
  TaskEither<LedgerFailure, String> bootstrapPersonalLedger({String? name, String? baseCurrencyCode});

  /// Returns all ledgers owned by the signed-in user ordered by creation time.
  TaskEither<LedgerFailure, List<Ledger>> getAll();

  /// Creates a new ledger seeded with starter wallets and categories.
  TaskEither<LedgerFailure, Ledger> create({required String name, required String baseCurrencyCode});

  /// Updates an existing ledger's name and base currency code.
  ///
  /// Returns [LedgerBaseCurrencyLockedFailure] when changing the base currency of a ledger that has transactions.
  TaskEither<LedgerFailure, Ledger> update({
    required String id,
    required String name,
    required String baseCurrencyCode,
  });

  /// Duplicates an existing ledger's active wallets (zero opening balance) and category hierarchy.
  TaskEither<LedgerFailure, Ledger> duplicate({
    required String sourceLedgerId,
    required String name,
    required String baseCurrencyCode,
  });

  /// Deletes the ledger identified by [id] along with its wallets, categories, and transactions.
  ///
  /// Returns [LedgerLastRemainingFailure] when attempting to delete the user's only remaining ledger.
  TaskEither<LedgerFailure, Unit> delete(String id);
}
