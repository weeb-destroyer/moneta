/// Calendar month value object used to scope ledger transaction queries.
class LedgerMonth {
  /// Creates a calendar month for [year] and [month] (1 through 12).
  const LedgerMonth({required this.year, required this.month});

  /// Creates a [LedgerMonth] matching the current local calendar month, or [now] when supplied.
  factory LedgerMonth.current([DateTime? now]) {
    final reference = now ?? DateTime.now();
    return LedgerMonth(year: reference.year, month: reference.month);
  }

  /// Four-digit calendar year.
  final int year;

  /// One-indexed calendar month (`1` = January, `12` = December).
  final int month;

  /// Inclusive local start timestamp of this month (`YYYY-MM-01 00:00:00`).
  DateTime get startAt => DateTime(year, month);

  /// Exclusive local end timestamp of this month (start of the following month).
  DateTime get endAt => DateTime(year, month + 1);

  /// Returns the immediately preceding calendar month.
  LedgerMonth get previous => month == DateTime.january
      ? LedgerMonth(year: year - 1, month: DateTime.december)
      : LedgerMonth(year: year, month: month - 1);

  /// Returns the immediately following calendar month.
  LedgerMonth get next => month == DateTime.december
      ? LedgerMonth(year: year + 1, month: DateTime.january)
      : LedgerMonth(year: year, month: month + 1);

  /// Whether this month matches the current local calendar month (or [now] when supplied).
  bool isCurrentMonth([DateTime? now]) {
    final current = LedgerMonth.current(now);
    return year == current.year && month == current.month;
  }

  /// Whether [timestamp] (evaluated in local time) falls within `[startAt, endAt)`.
  bool contains(DateTime timestamp) {
    final local = timestamp.toLocal();
    return !local.isBefore(startAt) && local.isBefore(endAt);
  }

  @override
  bool operator ==(Object other) => other is LedgerMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => 'LedgerMonth($year-${month.toString().padLeft(2, '0')})';
}
