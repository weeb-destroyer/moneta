import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';

import '../../ledger/models/models.dart';

/// Number of calendar months included in the trailing cash-flow comparison chart.
const _monthCount = 6;

/// Aggregated income and expense totals for a single calendar month.
class MonthlyCashFlowBar {
  /// Creates a monthly cash-flow bar entry.
  const MonthlyCashFlowBar({required this.month, required this.incomeMinor, required this.expenseMinor});

  /// Calendar month represented by this bar pair.
  final LedgerMonth month;

  /// Sum of income transactions in base-currency minor units.
  final int incomeMinor;

  /// Sum of expense transactions in base-currency minor units.
  final int expenseMinor;

  /// Net cash flow (`income - expense`) in base-currency minor units.
  int get netMinor => incomeMinor - expenseMinor;
}

/// Six-month paired income vs. expense summary used by the overview vertical bar chart.
class MonthlyCashFlowSummary {
  /// Creates a monthly cash-flow summary.
  const MonthlyCashFlowSummary({required this.bars, required this.maxAmountMinor});

  /// Empty summary with zeroed bars.
  static const empty = MonthlyCashFlowSummary(bars: <MonthlyCashFlowBar>[], maxAmountMinor: 0);

  /// Ordered list of monthly bars from oldest to newest (length 6 when constructed via [MonthlyCashFlowSummary.lastSixMonths]).
  final List<MonthlyCashFlowBar> bars;

  /// Maximum single income or expense value across [bars], used to scale bar heights.
  final int maxAmountMinor;

  /// Aggregates [transactions] into the 6 consecutive calendar months ending at [endMonth].
  ///
  /// Uses [dateBasis] (`transactedAt` vs `incurredAt`) to bucket each entry and ignores transfers.
  factory MonthlyCashFlowSummary.lastSixMonths({
    required LedgerMonth endMonth,
    required List<Transaction> transactions,
    required TransactionDateBasis dateBasis,
  }) {
    final months = <LedgerMonth>[];
    var cursor = endMonth;
    for (var i = 0; i < _monthCount; i++) {
      months.add(cursor);
      cursor = cursor.previous;
    }
    final orderedMonths = months.reversed.toList(growable: false);

    final incomeByMonth = <LedgerMonth, int>{for (final m in orderedMonths) m: 0};
    final expenseByMonth = <LedgerMonth, int>{for (final m in orderedMonths) m: 0};

    for (final tx in transactions) {
      if (tx.type == TransactionType.transfer || tx.baseAmountMinor <= 0) continue;
      final timestamp = switch (dateBasis) {
        TransactionDateBasis.transactedAt => tx.transactedAt,
        TransactionDateBasis.incurredAt => tx.incurredAt,
      };
      final local = timestamp.toLocal();
      final bucket = LedgerMonth(year: local.year, month: local.month);
      if (!incomeByMonth.containsKey(bucket)) continue;

      if (tx.type == TransactionType.income) {
        incomeByMonth[bucket] = incomeByMonth[bucket]! + tx.baseAmountMinor;
      } else {
        expenseByMonth[bucket] = expenseByMonth[bucket]! + tx.baseAmountMinor;
      }
    }

    var maxAmount = 0;
    final bars = <MonthlyCashFlowBar>[];
    for (final month in orderedMonths) {
      final income = incomeByMonth[month]!;
      final expense = expenseByMonth[month]!;
      maxAmount = math.max(maxAmount, math.max(income, expense));
      bars.add(MonthlyCashFlowBar(month: month, incomeMinor: income, expenseMinor: expense));
    }

    return MonthlyCashFlowSummary(bars: List.unmodifiable(bars), maxAmountMinor: maxAmount);
  }
}
