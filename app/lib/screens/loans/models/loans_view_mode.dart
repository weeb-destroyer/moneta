/// Layout mode controlling how tracked debts are grouped on the Loans screen.
enum LoansViewMode {
  /// Displays individual debt items in a flat list.
  byDebt,

  /// Groups debts under each contact with per-currency net summaries.
  byContact,
}
