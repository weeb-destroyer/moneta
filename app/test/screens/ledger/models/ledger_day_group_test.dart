import 'package:app/screens/ledger/models/models.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 26, 20, 15, 30);

  Transaction makeTx({required String id, required DateTime incurredAt, DateTime? transactedAt}) {
    return Transaction(
      id: id,
      ledgerId: 'ledger-1',
      type: TransactionType.expense,
      transactedAt: transactedAt ?? incurredAt,
      incurredAt: incurredAt,
      walletId: 'wallet-1',
      amountMinor: 50000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 50000,
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );
  }

  group('LedgerDayGroup.resolveTimestampForDate', () {
    test('uses current time-of-day when pickedDate is today', () {
      final resolved = LedgerDayGroup.resolveTimestampForDate(
        pickedDate: DateTime(2026, 12, 26),
        existingTransactions: const [],
        dateBasis: TransactionDateBasis.incurredAt,
        now: now,
      );

      expect(resolved, DateTime(2026, 12, 26, 20, 15, 30));
    });

    test('advances 1 minute past the latest transaction on an older date', () {
      final existing = [
        makeTx(id: 'tx-1', incurredAt: DateTime(2026, 12, 24, 9, 30)),
        makeTx(id: 'tx-2', incurredAt: DateTime(2026, 12, 24, 18, 45)),
        makeTx(id: 'tx-3', incurredAt: DateTime(2026, 12, 25, 22, 0)),
      ];

      final resolved = LedgerDayGroup.resolveTimestampForDate(
        pickedDate: DateTime(2026, 12, 24),
        existingTransactions: existing,
        dateBasis: TransactionDateBasis.incurredAt,
        now: now,
      );

      expect(resolved, DateTime(2026, 12, 24, 18, 46));
    });

    test('defaults to noon on an older date with no existing transactions and clamps to 23:59:59', () {
      final emptyDay = LedgerDayGroup.resolveTimestampForDate(
        pickedDate: DateTime(2026, 12, 20),
        existingTransactions: const [],
        dateBasis: TransactionDateBasis.incurredAt,
        now: now,
      );
      expect(emptyDay, DateTime(2026, 12, 20, 12, 0, 0));

      final nearMidnight = LedgerDayGroup.resolveTimestampForDate(
        pickedDate: DateTime(2026, 12, 24),
        existingTransactions: [makeTx(id: 'tx-late', incurredAt: DateTime(2026, 12, 24, 23, 59, 30))],
        dateBasis: TransactionDateBasis.incurredAt,
        now: now,
      );
      expect(nearMidnight, DateTime(2026, 12, 24, 23, 59, 59));
    });
  });

  group('LedgerDayGroup.resolveMoveToTopTimestamp', () {
    test('adds 1 second to the latest other transaction on the same day', () {
      final earlier = makeTx(id: 'tx-1', incurredAt: DateTime(2026, 12, 24, 9, 30, 0));
      final latest = makeTx(id: 'tx-2', incurredAt: DateTime(2026, 12, 24, 18, 45, 10));
      final otherDay = makeTx(id: 'tx-3', incurredAt: DateTime(2026, 12, 25, 22, 0, 0));

      final resolved = LedgerDayGroup.resolveMoveToTopTimestamp(
        transaction: earlier,
        existingTransactions: [earlier, latest, otherDay],
        dateBasis: TransactionDateBasis.incurredAt,
      );

      expect(resolved, DateTime(2026, 12, 24, 18, 45, 11));
    });

    test('advances 1 second when tied with the latest transaction on the same day', () {
      final txA = makeTx(id: 'tx-a', incurredAt: DateTime(2026, 12, 24, 12, 0, 0));
      final txB = makeTx(id: 'tx-b', incurredAt: DateTime(2026, 12, 24, 12, 0, 0));

      final resolved = LedgerDayGroup.resolveMoveToTopTimestamp(
        transaction: txA,
        existingTransactions: [txA, txB],
        dateBasis: TransactionDateBasis.incurredAt,
      );

      expect(resolved, DateTime(2026, 12, 24, 12, 0, 1));
    });

    test('returns null when transaction is already strictly the latest or sole entry on its day', () {
      final earlier = makeTx(id: 'tx-1', incurredAt: DateTime(2026, 12, 24, 9, 30, 0));
      final latest = makeTx(id: 'tx-2', incurredAt: DateTime(2026, 12, 24, 18, 45, 10));

      expect(
        LedgerDayGroup.resolveMoveToTopTimestamp(
          transaction: latest,
          existingTransactions: [earlier, latest],
          dateBasis: TransactionDateBasis.incurredAt,
        ),
        isNull,
      );
      expect(
        LedgerDayGroup.resolveMoveToTopTimestamp(
          transaction: earlier,
          existingTransactions: [earlier],
          dateBasis: TransactionDateBasis.incurredAt,
        ),
        isNull,
      );
    });

    test('clamps to 23:59:59 and returns null when already at 23:59:59', () {
      final earlier = makeTx(id: 'tx-1', incurredAt: DateTime(2026, 12, 24, 10, 0, 0));
      final atMidnight = makeTx(id: 'tx-2', incurredAt: DateTime(2026, 12, 24, 23, 59, 59));

      expect(
        LedgerDayGroup.resolveMoveToTopTimestamp(
          transaction: earlier,
          existingTransactions: [earlier, atMidnight],
          dateBasis: TransactionDateBasis.incurredAt,
        ),
        DateTime(2026, 12, 24, 23, 59, 59),
      );
      expect(
        LedgerDayGroup.resolveMoveToTopTimestamp(
          transaction: atMidnight,
          existingTransactions: [
            atMidnight,
            makeTx(id: 'tx-3', incurredAt: DateTime(2026, 12, 24, 23, 59, 59)),
          ],
          dateBasis: TransactionDateBasis.incurredAt,
        ),
        isNull,
      );
    });

    test('respects transactedAt dateBasis when grouping same-day transactions', () {
      final earlier = makeTx(
        id: 'tx-1',
        incurredAt: DateTime(2026, 12, 20, 12, 0, 0),
        transactedAt: DateTime(2026, 12, 24, 8, 0, 0),
      );
      final latest = makeTx(
        id: 'tx-2',
        incurredAt: DateTime(2026, 12, 21, 12, 0, 0),
        transactedAt: DateTime(2026, 12, 24, 17, 30, 5),
      );

      final resolved = LedgerDayGroup.resolveMoveToTopTimestamp(
        transaction: earlier,
        existingTransactions: [earlier, latest],
        dateBasis: TransactionDateBasis.transactedAt,
      );

      expect(resolved, DateTime(2026, 12, 24, 17, 30, 6));
    });
  });
}
