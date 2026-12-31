part of 'transaction.dart';

/// Contract for reading, creating, updating, and deleting transactions belonging to a ledger.
abstract class TransactionRepository extends BaseRepository<TransactionFailure> {
  /// Returns transactions across all user ledgers whose [dateBasis] timestamp falls in `[startAt, endAt)`.
  ///
  /// Optional filters narrow results by normalized [searchQuery] (`description` + `note`),
  /// [walletId] (matching either source or destination wallet), and [categoryIds].
  TaskEither<TransactionFailure, List<Transaction>> getAll({
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
    String? searchQuery,
    String? walletId,
    List<String>? categoryIds,
  });

  /// Returns transactions in [ledgerId] whose [dateBasis] timestamp falls in the half-open interval `[startAt, endAt)`.
  ///
  /// Optional filters narrow results by normalized [searchQuery] (`description` + `note`),
  /// [walletId] (matching either source or destination wallet), and [categoryIds].
  TaskEither<TransactionFailure, List<Transaction>> getByLedgerId({
    required String ledgerId,
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
    String? searchQuery,
    String? walletId,
    List<String>? categoryIds,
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
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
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
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
  });

  /// Permanently deletes the transaction identified by [id] and reverses its wallet balance impact.
  TaskEither<TransactionFailure, Unit> delete(String id);

  /// Returns the split-bill participants linked to the anchor expense identified by [transactionId].
  TaskEither<TransactionFailure, List<SplitExpenseParticipant>> getSplitParticipants(String transactionId);

  /// Atomically creates a split-bill expense anchor and linked `lend` + receivable debt rows for [splits].
  TaskEither<TransactionFailure, Transaction> createSplitExpense({
    required String ledgerId,
    required DateTime transactedAt,
    required String walletId,
    required String categoryId,
    required int myAmountMinor,
    required String currencyCode,
    required int baseMyAmountMinor,
    required String title,
    required List<SplitExpenseShareInput> splits,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? description,
    String? note,
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
  });

  /// Atomically updates an expense and its linked split-bill `lend` + receivable debt rows.
  ///
  /// Passing an empty [splits] list converts an existing split bill back into a regular single expense.
  TaskEither<TransactionFailure, Transaction> updateSplitExpense({
    required String id,
    required DateTime transactedAt,
    required String walletId,
    required String categoryId,
    required int myAmountMinor,
    required String currencyCode,
    required int baseMyAmountMinor,
    required List<SplitExpenseShareInput> splits,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? title,
    String? description,
    String? note,
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
  });

  /// Atomically deletes a split-bill expense anchor and all linked `lend` + receivable debt rows.
  TaskEither<TransactionFailure, Unit> deleteSplitExpense(String transactionId);

  /// Bulk-imports [items] (`expense` and `income` transactions with optional tagged contacts)
  /// and returns the total number of imported transactions.
  TaskEither<TransactionFailure, int> importTransactions(List<TransactionImportItem> items);
}
