import 'package:app/screens/home/models/models.dart';
import 'package:app/screens/ledger/models/models.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Transaction makeTx({
    required String id,
    required TransactionType type,
    required int baseAmountMinor,
    required DateTime transactedAt,
    DateTime? incurredAt,
  }) {
    return Transaction(
      id: id,
      ledgerId: 'ledger-1',
      type: type,
      transactedAt: transactedAt,
      incurredAt: incurredAt ?? transactedAt,
      walletId: 'wallet-1',
      amountMinor: baseAmountMinor,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: baseAmountMinor,
      createdBy: 'uid-1',
      createdAt: transactedAt,
      updatedAt: transactedAt,
    );
  }

  group('MonthlyCashFlowSummary.lastSixMonths', () {
    test('buckets income and expense into 6 chronological months and ignores transfers and older entries', () {
      const endMonth = LedgerMonth(year: 2026, month: 12);
      final transactions = [
        // Older than 6 months (June 2026) -> ignored
        makeTx(id: '0', type: TransactionType.income, baseAmountMinor: 999999, transactedAt: DateTime(2026, 6, 30)),
        // July 2026
        makeTx(id: '1', type: TransactionType.income, baseAmountMinor: 10000000, transactedAt: DateTime(2026, 7, 10)),
        makeTx(id: '2', type: TransactionType.expense, baseAmountMinor: 4000000, transactedAt: DateTime(2026, 7, 15)),
        // Transfer -> ignored
        makeTx(id: '3', type: TransactionType.transfer, baseAmountMinor: 2000000, transactedAt: DateTime(2026, 12, 5)),
        // December 2026
        makeTx(id: '4', type: TransactionType.income, baseAmountMinor: 12000000, transactedAt: DateTime(2026, 12, 1)),
        makeTx(id: '5', type: TransactionType.expense, baseAmountMinor: 3000000, transactedAt: DateTime(2026, 12, 20)),
        makeTx(id: '6', type: TransactionType.expense, baseAmountMinor: 500000, transactedAt: DateTime(2026, 12, 22)),
      ];

      final summary = MonthlyCashFlowSummary.lastSixMonths(
        endMonth: endMonth,
        transactions: transactions,
        dateBasis: TransactionDateBasis.incurredAt,
      );

      expect(summary.bars, hasLength(6));
      expect(summary.bars.first.month, const LedgerMonth(year: 2026, month: 7));
      expect(summary.bars.first.incomeMinor, 10000000);
      expect(summary.bars.first.expenseMinor, 4000000);
      expect(summary.bars.first.netMinor, 6000000);

      expect(summary.bars.last.month, endMonth);
      expect(summary.bars.last.incomeMinor, 12000000);
      expect(summary.bars.last.expenseMinor, 3500000);
      expect(summary.bars.last.netMinor, 8500000);

      expect(summary.maxAmountMinor, 12000000);
    });

    test('respects selected dateBasis when bucketing across months', () {
      const endMonth = LedgerMonth(year: 2026, month: 12);
      final tx = makeTx(
        id: '1',
        type: TransactionType.expense,
        baseAmountMinor: 500000,
        transactedAt: DateTime(2026, 11, 28),
        incurredAt: DateTime(2026, 12, 2),
      );

      final byIncurred = MonthlyCashFlowSummary.lastSixMonths(
        endMonth: endMonth,
        transactions: [tx],
        dateBasis: TransactionDateBasis.incurredAt,
      );
      expect(byIncurred.bars[4].expenseMinor, 0);
      expect(byIncurred.bars[5].expenseMinor, 500000);

      final byTransacted = MonthlyCashFlowSummary.lastSixMonths(
        endMonth: endMonth,
        transactions: [tx],
        dateBasis: TransactionDateBasis.transactedAt,
      );
      expect(byTransacted.bars[4].expenseMinor, 500000);
      expect(byTransacted.bars[5].expenseMinor, 0);
    });
  });
}
