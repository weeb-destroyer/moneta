import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';

/// Groups ledger transactions occurring on the same local calendar day.
class LedgerDayGroup {
  /// Creates a day group for [date] and its [transactions].
  const LedgerDayGroup({required this.date, required this.transactions});

  /// Local calendar date (`YYYY-MM-DD 00:00:00`) shared by [transactions].
  final DateTime date;

  /// Transactions grouped under [date], ordered from newest to oldest.
  final List<Transaction> transactions;

  /// Resolves the timestamp on [tx] corresponding to [dateBasis].
  static DateTime _timestampFor(Transaction tx, TransactionDateBasis dateBasis) => switch (dateBasis) {
    TransactionDateBasis.transactedAt => tx.transactedAt,
    TransactionDateBasis.incurredAt => tx.incurredAt,
  };

  /// Groups [transactions] by local calendar day of [dateBasis], sorted newest day first.
  static List<LedgerDayGroup> groupTransactions(
    List<Transaction> transactions, {
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
  }) {
    if (transactions.isEmpty) return const <LedgerDayGroup>[];

    final grouped = <DateTime, List<Transaction>>{};
    for (final tx in transactions) {
      final local = _timestampFor(tx, dateBasis).toLocal();
      final day = DateTime(local.year, local.month, local.day);
      (grouped[day] ??= <Transaction>[]).add(tx);
    }

    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final day in sortedDays)
        LedgerDayGroup(
          date: day,
          transactions: List<Transaction>.unmodifiable(
            grouped[day]!..sort((a, b) => _timestampFor(b, dateBasis).compareTo(_timestampFor(a, dateBasis))),
          ),
        ),
    ];
  }
}
