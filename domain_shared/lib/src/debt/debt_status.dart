/// Settlement lifecycle status derived from a debt's remaining principal balance.
enum DebtStatus {
  /// No principal repayments have been recorded yet.
  open,

  /// Some principal has been repaid, with a positive balance still remaining.
  partial,

  /// The full principal balance has been settled (`remainingMinor == 0`).
  settled,
}
