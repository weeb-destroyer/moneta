/// Financial direction of a recorded ledger transaction.
enum TransactionType {
  /// Outgoing spending that reduces the source wallet balance.
  expense,

  /// Incoming revenue that increases the source wallet balance.
  income,

  /// Internal movement between two wallets in the same ledger.
  transfer,
}
