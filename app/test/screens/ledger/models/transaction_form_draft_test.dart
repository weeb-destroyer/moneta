import 'package:app/screens/ledger/models/models.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 24, 12);

  group('TransactionFormDraft.computeEqualSplitMinor', () {
    test('divides exact multiples evenly across participants plus user', () {
      expect(TransactionFormDraft.computeEqualSplitMinor(totalMinor: 300000, participantCount: 2), 100000);
      expect(TransactionFormDraft.computeEqualSplitMinor(totalMinor: 200000, participantCount: 1), 100000);
    });

    test('floors participant share so the user absorbs integer remainder', () {
      expect(TransactionFormDraft.computeEqualSplitMinor(totalMinor: 100000, participantCount: 2), 33333);
      // User share = 100000 - 33333 * 2 = 33334
    });

    test('returns null when participantCount is invalid or total is too small', () {
      expect(TransactionFormDraft.computeEqualSplitMinor(totalMinor: 100000, participantCount: 0), isNull);
      expect(TransactionFormDraft.computeEqualSplitMinor(totalMinor: 2, participantCount: 2), isNull);
    });
  });

  group('TransactionFormDraft split validation and result building', () {
    test('builds split result with user remainder share and fallback category title', () {
      final draft = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.expense,
        amountInput: '100000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-1',
        isSplit: true,
        fallbackSplitTitle: 'Ăn uống',
        splitRows: const [
          TransactionSplitRowDraft(contactId: 'c-1', amountInput: '33333'),
          TransactionSplitRowDraft(contactId: 'c-2', amountInput: '33333'),
        ],
      );

      expect(draft.parsedOthersTotalMinor, 66666);
      expect(draft.parsedMyShareMinor, 33334);
      expect(draft.hasDuplicateSplitContacts, isFalse);
      expect(draft.isSplitValid, isTrue);

      final result = draft.toResult();
      expect(result, isNotNull);
      expect(result!.amountMinor, 33334);
      expect(result.baseAmountMinor, 33334);
      expect(result.splitTitle, 'Ăn uống');
      expect(result.requiresSplitRpc, isTrue);
      expect(result.splitShares, hasLength(2));
      expect(result.splitShares.first.contactId, 'c-1');
      expect(result.splitShares.first.amountMinor, 33333);
    });

    test('rejects duplicate contacts in split rows', () {
      final draft = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.expense,
        amountInput: '300000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-1',
        isSplit: true,
        fallbackSplitTitle: 'Ăn uống',
        splitRows: const [
          TransactionSplitRowDraft(contactId: 'c-1', amountInput: '100000'),
          TransactionSplitRowDraft(contactId: 'c-1', amountInput: '100000'),
        ],
      );

      expect(draft.hasDuplicateSplitContacts, isTrue);
      expect(draft.isSplitValid, isFalse);
      expect(draft.toResult(), isNull);
    });

    test('rejects when participant shares equal or exceed total bill', () {
      final draft = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.expense,
        amountInput: '200000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-1',
        isSplit: true,
        fallbackSplitTitle: 'Ăn uống',
        splitRows: const [
          TransactionSplitRowDraft(contactId: 'c-1', amountInput: '100000'),
          TransactionSplitRowDraft(contactId: 'c-2', amountInput: '100000'),
        ],
      );

      expect(draft.parsedMyShareMinor, 0);
      expect(draft.isSplitValid, isFalse);
      expect(draft.toResult(), isNull);
    });

    test('preserves requiresSplitRpc when converting an existing split bill back to regular expense', () {
      final draft = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.expense,
        amountInput: '300000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-1',
        isSplit: false,
        initiallyWasSplit: true,
      );

      final result = draft.toResult();
      expect(result, isNotNull);
      expect(result!.amountMinor, 300000);
      expect(result.splitShares, isEmpty);
      expect(result.initiallyWasSplit, isTrue);
      expect(result.requiresSplitRpc, isTrue);
    });
  });

  group('TransactionFormDraft event reminders', () {
    test('resolves custom reminder title and date for expense transactions', () {
      final remindAt = DateTime(2027, 1, 25);
      final draft = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.expense,
        amountInput: '260000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-1',
        description: 'Netflix',
        hasReminder: true,
        reminderAt: remindAt,
        reminderTitle: '  Gia hạn Netflix  ',
      );

      final result = draft.toResult();
      expect(result, isNotNull);
      expect(result!.reminderAt, remindAt);
      expect(result.reminderTitle, 'Gia hạn Netflix');
    });

    test('falls back to description then category name when reminder title is blank', () {
      final remindAt = DateTime(2027, 1, 25);
      final withDescription = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.expense,
        amountInput: '260000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-1',
        description: 'iCloud+ 200GB',
        fallbackSplitTitle: 'Dịch vụ',
        hasReminder: true,
        reminderAt: remindAt,
      );
      expect(withDescription.toResult()?.reminderTitle, 'iCloud+ 200GB');

      final withCategoryOnly = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.expense,
        amountInput: '260000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-1',
        fallbackSplitTitle: 'Dịch vụ',
        hasReminder: true,
        reminderAt: remindAt,
      );
      expect(withCategoryOnly.toResult()?.reminderTitle, 'Dịch vụ');
    });

    test('ignores reminder fields for non-expense transactions', () {
      final draft = TransactionFormDraft(
        ledgerId: 'ledger-1',
        ledgerBaseCurrencyCode: 'VND',
        type: TransactionType.income,
        amountInput: '1000000',
        transactedAt: now,
        incurredAt: now,
        walletId: 'wallet-1',
        walletCurrencyCode: 'VND',
        categoryId: 'cat-income',
        hasReminder: true,
        reminderAt: DateTime(2027, 1, 25),
        reminderTitle: 'Should be ignored',
      );

      expect(draft.isReminderActive, isFalse);
      final result = draft.toResult();
      expect(result, isNotNull);
      expect(result!.reminderAt, isNull);
      expect(result.reminderTitle, isNull);
    });

    test('addCalendarMonths clamps month-end dates accurately', () {
      final jan31 = DateTime(2027, 1, 31, 10, 30);
      final plusOneMonth = TransactionFormDraft.addCalendarMonths(jan31, 1);
      expect(plusOneMonth, DateTime(2027, 2, 28, 10, 30));
    });
  });
}
