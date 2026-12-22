part of 'transaction.dart';

/// Contract for reading, creating, updating, and deleting transactions belonging to a ledger.
abstract class TransactionRepository extends BaseRepository<TransactionFailure> {
  /// Returns transactions across all user ledgers whose [dateBasis] timestamp falls in `[startAt, endAt)`.
  TaskEither<TransactionFailure, List<Transaction>> getAll({
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
  });

  /// Returns transactions in [ledgerId] whose [dateBasis] timestamp falls in the half-open interval `[startAt, endAt)`.
  TaskEither<TransactionFailure, List<Transaction>> getByLedgerId({
    required String ledgerId,
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
  });

  /// Creates a new transaction in [ledgerId] and returns the persisted [Transaction].
  TaskEither<TransactionFailure, Transaction> create({
    required String ledgerId,
    required TransactionType type,
    required DateTime transactedAt,
    required String walletId,
    required int amountMinor,
    required String currencyCode,
    required int baseAmountMinor,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? categoryId,
    String? destinationWalletId,
    int? destinationAmountMinor,
    String? destinationCurrencyCode,
    String? description,
    String? note,
  });

  /// Updates an existing transaction identified by [id] and returns the updated [Transaction].
  TaskEither<TransactionFailure, Transaction> update({
    required String id,
    required TransactionType type,
    required DateTime transactedAt,
    required String walletId,
    required int amountMinor,
    required String currencyCode,
    required int baseAmountMinor,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? categoryId,
    String? destinationWalletId,
    int? destinationAmountMinor,
    String? destinationCurrencyCode,
    String? description,
    String? note,
  });

  /// Permanently deletes the transaction identified by [id] and reverses its wallet balance impact.
  TaskEither<TransactionFailure, Unit> delete(String id);
}
