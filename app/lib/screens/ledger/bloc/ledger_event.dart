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
  }) = _LedgerTransactionUpdated;

  /// Permanently deletes the transaction identified by [id] and refreshes the active ledger state.
  const factory LedgerEvent.transactionDeleted(String id) = _LedgerTransactionDeleted;
}
