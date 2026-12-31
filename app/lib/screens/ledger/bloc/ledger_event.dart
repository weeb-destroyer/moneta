part of 'ledger_bloc.dart';

/// Events handled by [LedgerBloc].
@freezed
abstract class LedgerEvent with _$LedgerEvent {
  /// Loads ledgers (bootstrapping a default ledger if needed), categories, wallets, and transactions for [initialMonth].
  const factory LedgerEvent.started({LedgerMonth? initialMonth}) = _LedgerStarted;

  /// Retries loading the current ledger and month after a failure.
  const factory LedgerEvent.retryRequested() = _LedgerRetryRequested;

  /// Reloads ledgers, categories, wallets, and transactions for the active ledger and month.
  const factory LedgerEvent.refreshed() = _LedgerRefreshed;

  /// Switches the active ledger to [ledgerId], or shows transactions across all ledgers when `null`.
  const factory LedgerEvent.ledgerSelected(String? ledgerId) = _LedgerSelected;

  /// Changes the displayed calendar month to [month] and loads its transactions.
  const factory LedgerEvent.monthChanged(LedgerMonth month) = _LedgerMonthChanged;

  /// Changes the active timestamp basis (`transactedAt` vs `incurredAt`) and reloads transactions.
  const factory LedgerEvent.dateBasisChanged(TransactionDateBasis dateBasis) = _LedgerDateBasisChanged;

  /// Updates the transaction content search query (`description` + `note`) and reloads monthly transactions.
  const factory LedgerEvent.searchQueryChanged(String query) = _LedgerSearchQueryChanged;

  /// Filters monthly transactions by [walletId] (`null` shows all wallets) and reloads transactions.
  const factory LedgerEvent.walletFilterChanged(String? walletId) = _LedgerWalletFilterChanged;

  /// Filters monthly transactions by [categoryId] (`null` shows all categories) and reloads transactions.
  const factory LedgerEvent.categoryFilterChanged(String? categoryId) = _LedgerCategoryFilterChanged;

  /// Clears active search query, wallet filter, and category filter, then reloads monthly transactions.
  const factory LedgerEvent.filtersCleared() = _LedgerFiltersCleared;

  /// Persists a newly created transaction and refreshes the active ledger state.
  const factory LedgerEvent.transactionCreated({
    required String ledgerId,
    required TransactionType type,
    required DateTime transactedAt,
    required DateTime incurredAt,
    required String walletId,
    required int amountMinor,
    required String currencyCode,
    required double exchangeRate,
    required int baseAmountMinor,
    String? categoryId,
    String? destinationWalletId,
    int? destinationAmountMinor,
    String? destinationCurrencyCode,
    String? description,
    String? note,
    @Default(<String>[]) List<String> contactIds,
    DateTime? reminderAt,
    String? reminderTitle,
  }) = _LedgerTransactionCreated;

  /// Persists changes to an existing transaction identified by [id] and refreshes the active ledger state.
  const factory LedgerEvent.transactionUpdated({
    required String id,
    required TransactionType type,
    required DateTime transactedAt,
    required DateTime incurredAt,
    required String walletId,
    required int amountMinor,
    required String currencyCode,
    required double exchangeRate,
    required int baseAmountMinor,
    String? categoryId,
    String? destinationWalletId,
    int? destinationAmountMinor,
    String? destinationCurrencyCode,
    String? description,
    String? note,
    @Default(<String>[]) List<String> contactIds,
    DateTime? reminderAt,
    String? reminderTitle,
  }) = _LedgerTransactionUpdated;

  /// Permanently deletes the transaction identified by [id] and refreshes the active ledger state.
  const factory LedgerEvent.transactionDeleted(String id) = _LedgerTransactionDeleted;

  /// Moves [transaction] to the top of its local calendar day by advancing its active timestamp
  /// 1 second past the latest other transaction on that day.
  const factory LedgerEvent.transactionMovedToTopOfDay(Transaction transaction) = _LedgerTransactionMovedToTopOfDay;

  /// Creates a new contact owned by the signed-in user for inline split-bill selection.
  const factory LedgerEvent.contactCreated({required String name}) = _LedgerContactCreated;

  /// Loads split-bill participants linked to the anchor expense identified by [transactionId].
  const factory LedgerEvent.splitParticipantsRequested(String transactionId) = _LedgerSplitParticipantsRequested;

  /// Atomically creates a split-bill expense anchor and linked `lend` + receivable debt entries.
  const factory LedgerEvent.splitExpenseCreated({
    required String ledgerId,
    required DateTime transactedAt,
    required DateTime incurredAt,
    required String walletId,
    required String categoryId,
    required int myAmountMinor,
    required String currencyCode,
    required double exchangeRate,
    required int baseMyAmountMinor,
    required String title,
    required List<SplitExpenseShareInput> splits,
    String? description,
    String? note,
    @Default(<String>[]) List<String> contactIds,
    DateTime? reminderAt,
    String? reminderTitle,
  }) = _LedgerSplitExpenseCreated;

  /// Atomically updates an expense and its linked split-bill `lend` + receivable debt entries.
  const factory LedgerEvent.splitExpenseUpdated({
    required String id,
    required DateTime transactedAt,
    required DateTime incurredAt,
    required String walletId,
    required String categoryId,
    required int myAmountMinor,
    required String currencyCode,
    required double exchangeRate,
    required int baseMyAmountMinor,
    required List<SplitExpenseShareInput> splits,
    String? title,
    String? description,
    String? note,
    @Default(<String>[]) List<String> contactIds,
    DateTime? reminderAt,
    String? reminderTitle,
  }) = _LedgerSplitExpenseUpdated;

  /// Atomically deletes a split-bill expense anchor and all linked `lend` + receivable debt entries.
  const factory LedgerEvent.splitExpenseDeleted(String transactionId) = _LedgerSplitExpenseDeleted;

  /// Creates a receivable loan and its linked `lend` transaction when the user picks the "Cho vay" category.
  ///
  /// When [contactId] is `null`, the loan is grouped under the `"Không xác định"` contact (created if absent).
  const factory LedgerEvent.lendingDebtCreated({
    required String ledgerId,
    required String walletId,
    required DateTime transactedAt,
    required int amountMinor,
    required String currencyCode,
    required double exchangeRate,
    required int baseAmountMinor,
    required String title,
    String? contactId,
    String? note,
  }) = _LedgerLendingDebtCreated;

  /// Loads transactions across the last 6 calendar months for the overview cash-flow bar chart.
  const factory LedgerEvent.recentTransactionsRequested() = _LedgerRecentTransactionsRequested;

  /// Selects the ledger scope (`null` for all ledgers) for the Overview income/expense reports.
  const factory LedgerEvent.overviewLedgerSelected(String? ledgerId) = _LedgerOverviewLedgerSelected;
}
