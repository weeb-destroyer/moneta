/// Filter tabs controlling which debts appear on the Loans screen.
enum LoansFilter {
  /// Displays all debts regardless of direction or status.
  all,

  /// Displays open and partially settled receivable (lent) debts.
  receivable,

  /// Displays open and partially settled payable (borrowed) debts.
  payable,

  /// Displays fully settled debts.
  settled,
}
