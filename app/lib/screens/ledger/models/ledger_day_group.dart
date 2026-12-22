import 'package:domain/domain.dart';

/// Groups ledger transactions occurring on the same local calendar day.
class LedgerDayGroup {
  /// Creates a day group for [date] and its [transactions].
  const LedgerDayGroup({required this.date, required this.transactions});

  /// Local calendar date (`YYYY-MM-DD 00:00:00`) shared by [transactions].
  final DateTime date;

  /// Transactions executed on [date], ordered from newest to oldest.
  final List<Transaction> transactions;

  /// Groups [transactions] by local calendar day of [Transaction.transactedAt], sorted newest day first.
  static List<LedgerDayGroup> groupTransactions(List<Transaction> transactions) {
    if (transactions.isEmpty) return const <LedgerDayGroup>[];

    final grouped = <DateTime, List<Transaction>>{};
    for (final tx in transactions) {
      final local = tx.transactedAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      (grouped[day] ??= <Transaction>[]).add(tx);
    }

    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final day in sortedDays)
        LedgerDayGroup(
          date: day,
          transactions: List<Transaction>.unmodifiable(
            grouped[day]!..sort((a, b) => b.transactedAt.compareTo(a.transactedAt)),
          ),
        ),
    ];
  }
}
