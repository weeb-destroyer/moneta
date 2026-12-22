/// Timestamp basis used when filtering, ordering, and grouping ledger transactions.
enum TransactionDateBasis {
  /// Cash-basis transaction date (`transacted_at`): when money actually entered or left a wallet.
  transactedAt,

  /// Accrual-basis incurred date (`incurred_at`): when the underlying expense or income actually occurred.
  incurredAt,
}
