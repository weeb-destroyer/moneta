import 'package:app/screens/ledger/models/models.dart';
import 'package:app/screens/reports/models/models.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final timestamp = DateTime.utc(2026, 1, 1);

  Wallet buildWallet({
    required String id,
    required String name,
    required int openingBalanceMinor,
    required int currentBalanceMinor,
    String currencyCode = 'VND',
    bool includeInTotal = true,
  }) => Wallet(
    id: id,
    ownerId: 'uid-1',
    name: name,
    type: WalletType.bank,
    currencyCode: currencyCode,
    openingBalanceMinor: openingBalanceMinor,
    currentBalanceMinor: currentBalanceMinor,
    sortOrder: 1,
    isArchived: false,
    includeInTotal: includeInTotal,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  Transaction buildTx({
    required String id,
    required TransactionType type,
    required DateTime transactedAt,
    DateTime? incurredAt,
    required String walletId,
    required int amountMinor,
    String currencyCode = 'VND',
    String? destinationWalletId,
    int? destinationAmountMinor,
    String? destinationCurrencyCode,
  }) => Transaction(
    id: id,
    ledgerId: 'ledger-1',
    type: type,
    transactedAt: transactedAt,
    incurredAt: incurredAt ?? transactedAt,
    walletId: walletId,
    amountMinor: amountMinor,
    currencyCode: currencyCode,
    exchangeRate: 1.0,
    baseAmountMinor: amountMinor,
    destinationWalletId: destinationWalletId,
    destinationAmountMinor: destinationAmountMinor,
    destinationCurrencyCode: destinationCurrencyCode,
    createdBy: 'uid-1',
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  group('WalletBalanceReport.buildRows', () {
    test('computes opening, closing, and net change across income, expense, transfer, and debt flows', () {
      // Wallet A: initial 1,000,000
      // Feb: +500,000 (income), -150,000 (expense), -200,000 (transfer to B), -50,000 (lend) => delta +100,000
      // Mar: +300,000 (repayIn), -100,000 (repayOut) => delta +200,000
      // Current balance = 1,000,000 + 100,000 + 200,000 = 1,300,000
      final walletA = buildWallet(
        id: 'w-a',
        name: 'Bank VND',
        openingBalanceMinor: 1000000,
        currentBalanceMinor: 1300000,
      );
      // Wallet B (USD): initial 5000 ($50.00)
      // Feb: +800 (transfer from A), +200 (borrow) => delta +1000
      // Mar: none
      // Current balance = 6000
      final walletB = buildWallet(
        id: 'w-b',
        name: 'USD Account',
        currencyCode: 'USD',
        openingBalanceMinor: 5000,
        currentBalanceMinor: 6000,
        includeInTotal: false,
      );

      final transactions = <Transaction>[
        buildTx(
          id: 'tx-1',
          type: TransactionType.income,
          transactedAt: DateTime(2026, 2, 2),
          walletId: 'w-a',
          amountMinor: 500000,
        ),
        buildTx(
          id: 'tx-2',
          type: TransactionType.expense,
          transactedAt: DateTime(2026, 2, 5),
          walletId: 'w-a',
          amountMinor: 150000,
        ),
        buildTx(
          id: 'tx-3',
          type: TransactionType.transfer,
          transactedAt: DateTime(2026, 2, 10),
          walletId: 'w-a',
          amountMinor: 200000,
          destinationWalletId: 'w-b',
          destinationAmountMinor: 800,
          destinationCurrencyCode: 'USD',
        ),
        buildTx(
          id: 'tx-4',
          type: TransactionType.lend,
          transactedAt: DateTime(2026, 2, 15),
          walletId: 'w-a',
          amountMinor: 50000,
        ),
        buildTx(
          id: 'tx-5',
          type: TransactionType.borrow,
          transactedAt: DateTime(2026, 2, 20),
          walletId: 'w-b',
          amountMinor: 200,
          currencyCode: 'USD',
        ),
        buildTx(
          id: 'tx-6',
          type: TransactionType.repayIn,
          transactedAt: DateTime(2026, 3, 1),
          walletId: 'w-a',
          amountMinor: 300000,
        ),
        buildTx(
          id: 'tx-7',
          type: TransactionType.repayOut,
          transactedAt: DateTime(2026, 3, 10),
          walletId: 'w-a',
          amountMinor: 100000,
        ),
      ];

      final rows = WalletBalanceReport.buildRows(
        wallets: [walletA, walletB],
        transactionsFromStart: transactions,
        month: const LedgerMonth(year: 2026, month: 2),
        includedWalletIds: {'w-a'},
      );

      expect(rows, hasLength(2));

      expect(rows[0].wallet.id, 'w-a');
      expect(rows[0].openingBalanceMinor, 1000000);
      expect(rows[0].closingBalanceMinor, 1100000);
      expect(rows[0].netChangeMinor, 100000);
      expect(rows[0].isIncludedInTotal, isTrue);

      expect(rows[1].wallet.id, 'w-b');
      expect(rows[1].openingBalanceMinor, 5000);
      expect(rows[1].closingBalanceMinor, 6000);
      expect(rows[1].netChangeMinor, 1000);
      expect(rows[1].isIncludedInTotal, isFalse);
    });

    test('ignores transactions earlier than the reported month start', () {
      final wallet = buildWallet(id: 'w-1', name: 'Cash', openingBalanceMinor: 500000, currentBalanceMinor: 400000);
      final earlierTx = buildTx(
        id: 'tx-old',
        type: TransactionType.expense,
        transactedAt: DateTime(2026, 1, 31, 23, 59),
        walletId: 'w-1',
        amountMinor: 100000,
      );

      final rows = WalletBalanceReport.buildRows(
        wallets: [wallet],
        transactionsFromStart: [earlierTx],
        month: const LedgerMonth(year: 2026, month: 2),
        includedWalletIds: {'w-1'},
      );

      expect(rows.single.openingBalanceMinor, 400000);
      expect(rows.single.closingBalanceMinor, 400000);
      expect(rows.single.netChangeMinor, 0);
    });

    test('buckets transactions by incurredAt rather than transactedAt', () {
      // Wallet initial 1,000,000; expense of 250,000 incurred in Feb but paid in Mar => currentBalance = 750,000.
      final wallet = buildWallet(id: 'w-1', name: 'Cash', openingBalanceMinor: 1000000, currentBalanceMinor: 750000);
      final crossMonthTx = buildTx(
        id: 'tx-incur-feb',
        type: TransactionType.expense,
        transactedAt: DateTime(2026, 3, 2),
        incurredAt: DateTime(2026, 2, 28),
        walletId: 'w-1',
        amountMinor: 250000,
      );

      final febRows = WalletBalanceReport.buildRows(
        wallets: [wallet],
        transactionsFromStart: [crossMonthTx],
        month: const LedgerMonth(year: 2026, month: 2),
        includedWalletIds: {'w-1'},
      );
      expect(febRows.single.openingBalanceMinor, 1000000);
      expect(febRows.single.closingBalanceMinor, 750000);
      expect(febRows.single.netChangeMinor, -250000);

      final marRows = WalletBalanceReport.buildRows(
        wallets: [wallet],
        transactionsFromStart: const <Transaction>[],
        month: const LedgerMonth(year: 2026, month: 3),
        includedWalletIds: {'w-1'},
      );
      expect(marRows.single.openingBalanceMinor, 750000);
      expect(marRows.single.closingBalanceMinor, 750000);
      expect(marRows.single.netChangeMinor, 0);
    });
  });

  group('WalletBalanceReport.summarizeIncluded', () {
    test('aggregates only included wallets grouped by currency', () {
      final vndA = buildWallet(id: 'w-1', name: 'Cash', openingBalanceMinor: 0, currentBalanceMinor: 1000000);
      final vndB = buildWallet(id: 'w-2', name: 'Bank', openingBalanceMinor: 0, currentBalanceMinor: 2500000);
      final vndExcluded = buildWallet(
        id: 'w-3',
        name: 'Excluded',
        openingBalanceMinor: 0,
        currentBalanceMinor: 9000000,
        includeInTotal: false,
      );
      final usd = buildWallet(
        id: 'w-4',
        name: 'USD',
        currencyCode: 'usd',
        openingBalanceMinor: 0,
        currentBalanceMinor: 15000,
      );

      final rows = [
        WalletPeriodBalanceRow(
          wallet: vndA,
          openingBalanceMinor: 800000,
          closingBalanceMinor: 1000000,
          isIncludedInTotal: true,
        ),
        WalletPeriodBalanceRow(
          wallet: vndB,
          openingBalanceMinor: 2000000,
          closingBalanceMinor: 2500000,
          isIncludedInTotal: true,
        ),
        WalletPeriodBalanceRow(
          wallet: vndExcluded,
          openingBalanceMinor: 9000000,
          closingBalanceMinor: 9000000,
          isIncludedInTotal: false,
        ),
        WalletPeriodBalanceRow(
          wallet: usd,
          openingBalanceMinor: 12000,
          closingBalanceMinor: 15000,
          isIncludedInTotal: true,
        ),
      ];

      final summaries = WalletBalanceReport.summarizeIncluded(rows);

      expect(summaries, [
        const CurrencyAssetSummary(currencyCode: 'VND', openingTotalMinor: 2800000, closingTotalMinor: 3500000),
        const CurrencyAssetSummary(currencyCode: 'USD', openingTotalMinor: 12000, closingTotalMinor: 15000),
      ]);
      expect(summaries[0].netChangeMinor, 700000);
      expect(summaries[1].netChangeMinor, 3000);
    });
  });
}
