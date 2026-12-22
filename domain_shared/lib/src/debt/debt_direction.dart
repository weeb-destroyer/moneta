/// Direction of a tracked debt relative to the signed-in owner.
enum DebtDirection {
  /// Money owed to the owner (cho vay / phải thu).
  receivable,

  /// Money the owner owes to someone else (đi vay / phải trả).
  payable,
}
