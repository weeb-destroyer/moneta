/// Validated submission result popped by the debt settlement dialog.
class DebtSettlementFormResult {
  /// Creates a validated settlement form result.
  const DebtSettlementFormResult({
    required this.principalMinor,
    required this.interestMinor,
    required this.settledAt,
    required this.recordTransaction,
    this.ledgerId,
    this.walletId,
    this.interestCategoryId,
    this.note,
  });

  /// Positive principal amount settled in minor units.
  final int principalMinor;

  /// Non-negative optional interest amount in minor units.
  final int interestMinor;

  /// Date when the repayment or collection occurred.
  final DateTime settledAt;

  /// Whether principal (and optional interest) transactions should be recorded to a wallet.
  final bool recordTransaction;

  /// Ledger identifier when [recordTransaction] is `true`.
  final String? ledgerId;

  /// Wallet identifier when [recordTransaction] is `true`.
  final String? walletId;

  /// Category identifier for the interest transaction when [recordTransaction] is `true` and [interestMinor] > 0.
  final String? interestCategoryId;

  /// Optional trimmed note.
  final String? note;
}
