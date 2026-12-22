/// Financial direction of a recorded ledger transaction.
enum TransactionType {
  /// Outgoing spending that reduces the source wallet balance.
  expense,

  /// Incoming revenue that increases the source wallet balance.
  income,

  /// Internal movement between two wallets in the same ledger.
  transfer,

  /// Money lent to a contact, reducing the source wallet balance without affecting expense reports.
  lend,

  /// Money borrowed from a contact, increasing the source wallet balance without affecting income reports.
  borrow,

  /// Principal repayment collected from a contact, increasing the source wallet balance.
  repayIn,

  /// Principal repayment paid to a contact, reducing the source wallet balance.
  repayOut;

  /// Whether this transaction represents a debt principal cash flow managed through the Loans screen.
  bool get isDebtCashFlow =>
      this == TransactionType.lend ||
      this == TransactionType.borrow ||
      this == TransactionType.repayIn ||
      this == TransactionType.repayOut;
}
