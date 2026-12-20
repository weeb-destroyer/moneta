part of 'ledger.dart';

/// Contract for bootstrapping and reading the signed-in user's ledgers.
abstract class LedgerRepository extends BaseRepository<LedgerFailure> {
  /// Ensures the signed-in user has at least one personal ledger, returning its identifier.
  TaskEither<LedgerFailure, String> bootstrapPersonalLedger({String? name, String? baseCurrencyCode});

  /// Returns all ledgers owned by the signed-in user ordered by creation time.
  TaskEither<LedgerFailure, List<Ledger>> getAll();
}
