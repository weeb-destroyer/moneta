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

  /// Resolves the timestamp when creating a transaction on [pickedDate].
  ///
  /// Uses [now]'s time-of-day when [pickedDate] is today. For other dates, advances 1 minute past the
  /// latest existing transaction on that day in [existingTransactions] (clamped to `23:59:59`), or defaults
  /// to `12:00:00` when no transactions exist on that day yet.
  static DateTime resolveTimestampForDate({
    required DateTime pickedDate,
    required List<Transaction> existingTransactions,
    required TransactionDateBasis dateBasis,
    DateTime? now,
  }) {
    final referenceNow = (now ?? DateTime.now()).toLocal();
    final targetDay = DateTime(pickedDate.year, pickedDate.month, pickedDate.day);
    final today = DateTime(referenceNow.year, referenceNow.month, referenceNow.day);

    if (targetDay == today) {
      return DateTime(
        targetDay.year,
        targetDay.month,
        targetDay.day,
        referenceNow.hour,
        referenceNow.minute,
        referenceNow.second,
      );
    }

    DateTime? latestInDay;
    for (final tx in existingTransactions) {
      final local = _timestampFor(tx, dateBasis).toLocal();
      if (local.year == targetDay.year && local.month == targetDay.month && local.day == targetDay.day) {
        if (latestInDay == null || local.isAfter(latestInDay)) {
          latestInDay = local;
        }
      }
    }

    if (latestInDay == null) {
      return DateTime(targetDay.year, targetDay.month, targetDay.day, 12);
    }

    final endOfDay = DateTime(targetDay.year, targetDay.month, targetDay.day, 23, 59, 59);
    final next = latestInDay.add(const Duration(minutes: 1));
    return next.isAfter(endOfDay) ? endOfDay : next;
  }

  /// Resolves the timestamp needed to move [transaction] to the top of its local calendar day
  /// under [dateBasis], advancing 1 second past the latest other transaction on that day
  /// (clamped to `23:59:59`).
  ///
  /// Returns `null` when [transaction] is already strictly the latest transaction on its day
  /// or when no later timestamp is available within the same calendar day.
  static DateTime? resolveMoveToTopTimestamp({
    required Transaction transaction,
    required List<Transaction> existingTransactions,
    required TransactionDateBasis dateBasis,
  }) {
    final currentLocal = _timestampFor(transaction, dateBasis).toLocal();
    final targetDay = DateTime(currentLocal.year, currentLocal.month, currentLocal.day);

    DateTime? latestOtherInDay;
    for (final tx in existingTransactions) {
      if (tx.id == transaction.id) continue;
      final local = _timestampFor(tx, dateBasis).toLocal();
      if (local.year == targetDay.year && local.month == targetDay.month && local.day == targetDay.day) {
        if (latestOtherInDay == null || local.isAfter(latestOtherInDay)) {
          latestOtherInDay = local;
        }
      }
    }

    if (latestOtherInDay == null || currentLocal.isAfter(latestOtherInDay)) {
      return null;
    }

    final endOfDay = DateTime(targetDay.year, targetDay.month, targetDay.day, 23, 59, 59);
    final next = latestOtherInDay.add(const Duration(seconds: 1));
    final resolved = next.isAfter(endOfDay) ? endOfDay : next;
    return resolved.isAfter(currentLocal) ? resolved : null;
  }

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
