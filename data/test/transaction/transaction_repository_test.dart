import 'package:data/src/transaction/remote_client/transaction_api_client.dart';
import 'package:data/src/transaction/transaction_repository.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  late MockTransactionApiClient client;
  late TransactionRepositoryImpl repository;

  final startAt = DateTime(2026, 12);
  final endAt = DateTime(2027);
  final transactedAt = DateTime.utc(2026, 12, 20, 10, 30);
  final incurredAt = DateTime.utc(2026, 12, 19, 18);

  final expenseDto = TransactionDto(
    id: 'tx-1',
    ledgerId: 'ledger-1',
    type: 'expense',
    transactedAt: transactedAt,
    incurredAt: incurredAt,
    walletId: 'wallet-1',
    amountMinor: 150000,
    currencyCode: 'VND',
    exchangeRate: 1.0,
    baseAmountMinor: 150000,
    categoryId: 'cat-1',
    description: 'Ăn sáng đầu tuần',
    note: 'Phở bò',
    createdBy: 'uid-123',
    createdAt: transactedAt,
    updatedAt: transactedAt,
  );

  setUp(() {
    client = MockTransactionApiClient();
    repository = TransactionRepositoryImpl(client);
  });

  group('TransactionDto', () {
    test('parses numeric and string exchange_rate values cleanly', () {
      final fromString = TransactionDto.fromJson({
        'id': 'tx-1',
        'ledger_id': 'ledger-1',
        'type': 'expense',
        'transacted_at': transactedAt.toIso8601String(),
        'incurred_at': incurredAt.toIso8601String(),
        'wallet_id': 'wallet-1',
        'amount_minor': 1250,
        'currency_code': 'USD',
        'exchange_rate': '25400.50000000',
        'base_amount_minor': 317506,
        'category_id': 'cat-1',
        'created_by': 'uid-123',
        'created_at': transactedAt.toIso8601String(),
        'updated_at': transactedAt.toIso8601String(),
      });

      expect(fromString.exchangeRate, 25400.5);
      expect(fromString.toDomain().type, TransactionType.expense);
    });

    test('parses debt cash-flow types and group_id cleanly', () {
      final cases = <(String, TransactionType)>[
        ('lend', TransactionType.lend),
        ('borrow', TransactionType.borrow),
        ('repay_in', TransactionType.repayIn),
        ('repay_out', TransactionType.repayOut),
      ];

      for (final (rawType, expectedType) in cases) {
        final dto = TransactionDto.fromJson({
          'id': 'tx-debt',
          'ledger_id': 'ledger-1',
          'type': rawType,
          'transacted_at': transactedAt.toIso8601String(),
          'incurred_at': transactedAt.toIso8601String(),
          'wallet_id': 'wallet-1',
          'amount_minor': 500000,
          'currency_code': 'VND',
          'exchange_rate': 1,
          'base_amount_minor': 500000,
          'group_id': 'group-123',
          'created_by': 'uid-123',
          'created_at': transactedAt.toIso8601String(),
          'updated_at': transactedAt.toIso8601String(),
        });

        final domain = dto.toDomain();
        expect(domain.type, expectedType);
        expect(domain.type.isDebtCashFlow, isTrue);
        expect(domain.groupId, 'group-123');
      }
    });

    test('parses embedded debt counterparty contact from origin_debts, settlement_debts, and interest rows', () {
      final baseJson = <String, dynamic>{
        'id': 'tx-debt-1',
        'ledger_id': 'ledger-1',
        'type': 'lend',
        'transacted_at': transactedAt.toIso8601String(),
        'incurred_at': transactedAt.toIso8601String(),
        'wallet_id': 'wallet-1',
        'amount_minor': 500000,
        'currency_code': 'VND',
        'exchange_rate': 1,
        'base_amount_minor': 500000,
        'created_by': 'uid-123',
        'created_at': transactedAt.toIso8601String(),
        'updated_at': transactedAt.toIso8601String(),
      };

      final fromOrigin = TransactionDto.fromJson({
        ...baseJson,
        'origin_debts': [
          {
            'contact_id': 'contact-1',
            'contact': {'name': '  Nguyễn Văn An  '},
          },
        ],
        'settlement_debts': const <Object>[],
        'settlement_interest_debts': const <Object>[],
      }).toDomain();
      expect(fromOrigin.debtContactId, 'contact-1');
      expect(fromOrigin.debtContactName, 'Nguyễn Văn An');

      final fromSettlement = TransactionDto.fromJson({
        ...baseJson,
        'type': 'repay_in',
        'origin_debts': const <Object>[],
        'settlement_debts': [
          {
            'debt': {
              'contact_id': 'contact-2',
              'contact': {'name': 'Trần Bình'},
            },
          },
        ],
        'settlement_interest_debts': const <Object>[],
      }).toDomain();
      expect(fromSettlement.debtContactId, 'contact-2');
      expect(fromSettlement.debtContactName, 'Trần Bình');

      final fromInterest = TransactionDto.fromJson({
        ...baseJson,
        'type': 'income',
        'category_id': 'cat-interest',
        'origin_debts': const <Object>[],
        'settlement_debts': const <Object>[],
        'settlement_interest_debts': [
          {
            'debt': {
              'contact_id': 'contact-3',
              'contact': {'name': 'Lê Chi'},
            },
          },
        ],
      }).toDomain();
      expect(fromInterest.debtContactId, 'contact-3');
      expect(fromInterest.debtContactName, 'Lê Chi');
    });
  });

  group('TransactionRepositoryImpl', () {
    test('getAll delegates range and maps DTOs across all ledgers', () async {
      when(client.getAll(startAt: startAt, endAt: endAt)).thenAnswer((_) async => [expenseDto]);

      final result = await repository.getAll(startAt: startAt, endAt: endAt).run();

      expect(result.isRight(), isTrue);
      final items = result.fold((_) => const <Transaction>[], (value) => value);
      expect(items, hasLength(1));
      expect(items.first.description, 'Ăn sáng đầu tuần');
      verify(client.getAll(startAt: startAt, endAt: endAt)).called(1);
    });

    test('getAll forwards incurredAt dateBasis to client', () async {
      when(
        client.getAll(startAt: startAt, endAt: endAt, dateBasis: TransactionDateBasis.incurredAt),
      ).thenAnswer((_) async => [expenseDto]);

      final result = await repository
          .getAll(startAt: startAt, endAt: endAt, dateBasis: TransactionDateBasis.incurredAt)
          .run();

      expect(result.isRight(), isTrue);
      verify(client.getAll(startAt: startAt, endAt: endAt, dateBasis: TransactionDateBasis.incurredAt)).called(1);
    });

    test('getAll forwards trimmed searchQuery and omits blank searchQuery', () async {
      when(client.getAll(startAt: startAt, endAt: endAt, searchQuery: 'phở bò')).thenAnswer((_) async => [expenseDto]);
      when(client.getAll(startAt: startAt, endAt: endAt)).thenAnswer((_) async => [expenseDto]);

      final withQuery = await repository.getAll(startAt: startAt, endAt: endAt, searchQuery: '  phở bò  ').run();
      final withBlank = await repository.getAll(startAt: startAt, endAt: endAt, searchQuery: '   ').run();

      expect(withQuery.isRight(), isTrue);
      expect(withBlank.isRight(), isTrue);
      verify(client.getAll(startAt: startAt, endAt: endAt, searchQuery: 'phở bò')).called(1);
      verify(client.getAll(startAt: startAt, endAt: endAt)).called(1);
    });

    test('getByLedgerId forwards normalized walletId and deduplicated categoryIds', () async {
      when(
        client.getByLedgerId(
          ledgerId: 'ledger-1',
          startAt: startAt,
          endAt: endAt,
          walletId: 'wallet-1',
          categoryIds: const ['cat-1', 'cat-2'],
        ),
      ).thenAnswer((_) async => [expenseDto]);

      final result = await repository
          .getByLedgerId(
            ledgerId: 'ledger-1',
            startAt: startAt,
            endAt: endAt,
            walletId: '  wallet-1  ',
            categoryIds: const ['cat-1', ' ', 'cat-2', 'cat-1'],
          )
          .run();

      expect(result.isRight(), isTrue);
      verify(
        client.getByLedgerId(
          ledgerId: 'ledger-1',
          startAt: startAt,
          endAt: endAt,
          walletId: 'wallet-1',
          categoryIds: const ['cat-1', 'cat-2'],
        ),
      ).called(1);
    });

    test('getByLedgerId delegates range and maps DTOs to domain entities', () async {
      when(
        client.getByLedgerId(ledgerId: 'ledger-1', startAt: startAt, endAt: endAt),
      ).thenAnswer((_) async => [expenseDto]);

      final result = await repository.getByLedgerId(ledgerId: 'ledger-1', startAt: startAt, endAt: endAt).run();

      expect(result.isRight(), isTrue);
      final items = result.fold((_) => const <Transaction>[], (value) => value);
      expect(items, hasLength(1));
      expect(items.first.id, 'tx-1');
      expect(items.first.type, TransactionType.expense);
      expect(items.first.amountMinor, 150000);
      expect(items.first.categoryId, 'cat-1');
      expect(items.first.note, 'Phở bò');
      verify(client.getByLedgerId(ledgerId: 'ledger-1', startAt: startAt, endAt: endAt)).called(1);
    });

    test('getByLedgerId forwards incurredAt dateBasis to client', () async {
      when(
        client.getByLedgerId(
          ledgerId: 'ledger-1',
          startAt: startAt,
          endAt: endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenAnswer((_) async => [expenseDto]);

      final result = await repository
          .getByLedgerId(
            ledgerId: 'ledger-1',
            startAt: startAt,
            endAt: endAt,
            dateBasis: TransactionDateBasis.incurredAt,
          )
          .run();

      expect(result.isRight(), isTrue);
      verify(
        client.getByLedgerId(
          ledgerId: 'ledger-1',
          startAt: startAt,
          endAt: endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).called(1);
    });

    test('create builds normalized expense request DTO and maps response', () async {
      when(client.create(any)).thenAnswer((_) async => expenseDto);

      final result = await repository
          .create(
            ledgerId: 'ledger-1',
            type: TransactionType.expense,
            transactedAt: transactedAt,
            incurredAt: incurredAt,
            walletId: 'wallet-1',
            amountMinor: 150000,
            currencyCode: ' vnd ',
            baseAmountMinor: 150000,
            categoryId: 'cat-1',
            description: '  Ăn sáng đầu tuần  ',
            note: '  Phở bò  ',
          )
          .run();

      expect(result.isRight(), isTrue);
      final captured = verify(client.create(captureAny)).captured.single as TransactionCreateRequestDto;
      expect(captured.ledgerId, 'ledger-1');
      expect(captured.type, 'expense');
      expect(captured.transactedAt, transactedAt.toUtc().toIso8601String());
      expect(captured.incurredAt, incurredAt.toUtc().toIso8601String());
      expect(captured.currencyCode, 'VND');
      expect(captured.categoryId, 'cat-1');
      expect(captured.destinationWalletId, isNull);
      expect(captured.description, 'Ăn sáng đầu tuần');
      expect(captured.note, 'Phở bò');
    });

    test('create enforces transfer shape with null category and equal incurredAt', () async {
      final transferDto = TransactionDto(
        id: 'tx-2',
        ledgerId: 'ledger-1',
        type: 'transfer',
        transactedAt: transactedAt,
        incurredAt: transactedAt,
        walletId: 'wallet-1',
        amountMinor: 500000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 500000,
        destinationWalletId: 'wallet-2',
        destinationAmountMinor: 500000,
        destinationCurrencyCode: 'VND',
        createdBy: 'uid-123',
        createdAt: transactedAt,
        updatedAt: transactedAt,
      );
      when(client.create(any)).thenAnswer((_) async => transferDto);

      final result = await repository
          .create(
            ledgerId: 'ledger-1',
            type: TransactionType.transfer,
            transactedAt: transactedAt,
            incurredAt: incurredAt,
            walletId: 'wallet-1',
            amountMinor: 500000,
            currencyCode: 'vnd',
            baseAmountMinor: 500000,
            categoryId: 'ignored-cat',
            destinationWalletId: 'wallet-2',
            destinationAmountMinor: 500000,
            destinationCurrencyCode: 'vnd',
            note: '   ',
          )
          .run();

      expect(result.isRight(), isTrue);
      final captured = verify(client.create(captureAny)).captured.single as TransactionCreateRequestDto;
      expect(captured.type, 'transfer');
      expect(captured.incurredAt, transactedAt.toUtc().toIso8601String());
      expect(captured.categoryId, isNull);
      expect(captured.destinationWalletId, 'wallet-2');
      expect(captured.destinationAmountMinor, 500000);
      expect(captured.destinationCurrencyCode, 'VND');
      expect(captured.note, isNull);
    });

    test('update builds normalized expense request DTO and maps response', () async {
      when(client.update(id: 'tx-1', request: anyNamed('request'))).thenAnswer((_) async => expenseDto);

      final result = await repository
          .update(
            id: 'tx-1',
            type: TransactionType.expense,
            transactedAt: transactedAt,
            incurredAt: incurredAt,
            walletId: 'wallet-1',
            amountMinor: 150000,
            currencyCode: ' vnd ',
            baseAmountMinor: 150000,
            categoryId: 'cat-1',
            description: '  Ăn sáng đầu tuần  ',
            note: '  Phở bò  ',
          )
          .run();

      expect(result.isRight(), isTrue);
      final captured =
          verify(client.update(id: 'tx-1', request: captureAnyNamed('request'))).captured.single
              as TransactionUpdateRequestDto;
      expect(captured.type, 'expense');
      expect(captured.transactedAt, transactedAt.toUtc().toIso8601String());
      expect(captured.incurredAt, incurredAt.toUtc().toIso8601String());
      expect(captured.currencyCode, 'VND');
      expect(captured.categoryId, 'cat-1');
      expect(captured.destinationWalletId, isNull);
      expect(captured.description, 'Ăn sáng đầu tuần');
      expect(captured.note, 'Phở bò');
    });

    test('update enforces transfer shape with null category and equal incurredAt', () async {
      final transferDto = TransactionDto(
        id: 'tx-1',
        ledgerId: 'ledger-1',
        type: 'transfer',
        transactedAt: transactedAt,
        incurredAt: transactedAt,
        walletId: 'wallet-1',
        amountMinor: 500000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 500000,
        destinationWalletId: 'wallet-2',
        destinationAmountMinor: 500000,
        destinationCurrencyCode: 'VND',
        createdBy: 'uid-123',
        createdAt: transactedAt,
        updatedAt: transactedAt,
      );
      when(client.update(id: 'tx-1', request: anyNamed('request'))).thenAnswer((_) async => transferDto);

      final result = await repository
          .update(
            id: 'tx-1',
            type: TransactionType.transfer,
            transactedAt: transactedAt,
            incurredAt: incurredAt,
            walletId: 'wallet-1',
            amountMinor: 500000,
            currencyCode: 'vnd',
            baseAmountMinor: 500000,
            categoryId: 'ignored-cat',
            destinationWalletId: 'wallet-2',
            destinationAmountMinor: 500000,
            destinationCurrencyCode: 'vnd',
            description: '   ',
            note: '   ',
          )
          .run();

      expect(result.isRight(), isTrue);
      final captured =
          verify(client.update(id: 'tx-1', request: captureAnyNamed('request'))).captured.single
              as TransactionUpdateRequestDto;
      expect(captured.type, 'transfer');
      expect(captured.incurredAt, transactedAt.toUtc().toIso8601String());
      expect(captured.categoryId, isNull);
      expect(captured.destinationWalletId, 'wallet-2');
      expect(captured.destinationAmountMinor, 500000);
      expect(captured.destinationCurrencyCode, 'VND');
      expect(captured.description, isNull);
      expect(captured.note, isNull);
    });

    test('delete delegates transaction id and returns unit', () async {
      when(client.delete('tx-1')).thenAnswer((_) async {});

      final result = await repository.delete('tx-1').run();

      expect(result.isRight(), isTrue);
      verify(client.delete('tx-1')).called(1);
    });

    test('delete maps network exceptions to TransactionDefaultFailure', () async {
      when(client.delete('tx-1')).thenThrow(const NetworkException('Offline'));

      final result = await repository.delete('tx-1').run();

      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<TransactionDefaultFailure>());
      expect(failure?.type, FailureType.network);
    });

    test('maps database and network exceptions to typed TransactionFailures', () async {
      final cases = <(Exception, Type, FailureType)>[
        (
          const DatabaseException('Cannot record a transaction using an archived source wallet.'),
          TransactionArchivedWalletFailure,
          FailureType.custom,
        ),
        (
          const DatabaseException('Cannot record a transaction using an archived category.'),
          TransactionArchivedCategoryFailure,
          FailureType.custom,
        ),
        (
          const DatabaseException('Category type (income) must match transaction type (expense).'),
          TransactionInvalidReferenceFailure,
          FailureType.custom,
        ),
        (
          const DatabaseException('violates check constraint "transactions_amount_positive"'),
          TransactionInvalidAmountFailure,
          FailureType.custom,
        ),
        (const NetworkException('No connection'), TransactionDefaultFailure, FailureType.network),
      ];

      for (final (exception, expectedType, expectedFailureType) in cases) {
        when(client.create(any)).thenThrow(exception);

        final result = await repository
            .create(
              ledgerId: 'ledger-1',
              type: TransactionType.expense,
              transactedAt: transactedAt,
              walletId: 'wallet-1',
              amountMinor: 10000,
              currencyCode: 'VND',
              baseAmountMinor: 10000,
              categoryId: 'cat-1',
            )
            .run();

        final failure = result.fold((f) => f, (_) => null);
        expect(failure.runtimeType, expectedType);
        expect(failure?.type, expectedFailureType);
      }
    });

    test('getSplitParticipants maps RPC participant DTOs to domain entities', () async {
      const participantDto = SplitExpenseParticipantDto(
        debtId: 'debt-1',
        contactId: 'contact-1',
        contactName: 'An',
        transactionId: 'tx-lend-1',
        amountMinor: 100000,
        remainingMinor: 100000,
        hasSettlements: false,
      );
      when(client.getSplitParticipants('tx-1')).thenAnswer((_) async => [participantDto]);

      final result = await repository.getSplitParticipants('tx-1').run();

      expect(result.isRight(), isTrue);
      final participants = result.fold((_) => const <SplitExpenseParticipant>[], (v) => v);
      expect(participants, hasLength(1));
      expect(participants.first.debtId, 'debt-1');
      expect(participants.first.contactName, 'An');
      expect(participants.first.amountMinor, 100000);
      expect(participants.first.hasSettlements, isFalse);
    });

    test('createSplitExpense encodes split JSON payload and maps returned anchor expense', () async {
      when(
        client.createSplitExpense(
          ledgerId: 'ledger-1',
          walletId: 'wallet-1',
          categoryId: 'cat-1',
          transactedAt: transactedAt,
          incurredAt: incurredAt,
          myAmountMinor: 100000,
          currencyCode: 'VND',
          exchangeRate: 1.0,
          baseMyAmountMinor: 100000,
          title: 'Lẩu',
          description: 'Lẩu',
          note: 'Cuối tuần',
          splits: anyNamed('splits'),
        ),
      ).thenAnswer((_) async => expenseDto.copyWith(amountMinor: 100000, baseAmountMinor: 100000, groupId: 'grp-1'));

      final result = await repository
          .createSplitExpense(
            ledgerId: 'ledger-1',
            transactedAt: transactedAt,
            incurredAt: incurredAt,
            walletId: 'wallet-1',
            categoryId: 'cat-1',
            myAmountMinor: 100000,
            currencyCode: ' vnd ',
            baseMyAmountMinor: 100000,
            title: '  Lẩu  ',
            description: '  Lẩu  ',
            note: '  Cuối tuần  ',
            splits: const [
              SplitExpenseShareInput(contactId: 'contact-1', amountMinor: 100000, baseAmountMinor: 100000),
              SplitExpenseShareInput(contactId: 'contact-2', amountMinor: 100000, baseAmountMinor: 100000),
            ],
          )
          .run();

      expect(result.isRight(), isTrue);
      final captured =
          verify(
                client.createSplitExpense(
                  ledgerId: 'ledger-1',
                  walletId: 'wallet-1',
                  categoryId: 'cat-1',
                  transactedAt: transactedAt,
                  incurredAt: incurredAt,
                  myAmountMinor: 100000,
                  currencyCode: 'VND',
                  exchangeRate: 1.0,
                  baseMyAmountMinor: 100000,
                  title: 'Lẩu',
                  description: 'Lẩu',
                  note: 'Cuối tuần',
                  splits: captureAnyNamed('splits'),
                ),
              ).captured.single
              as List<Map<String, dynamic>>;
      expect(captured, [
        {'contact_id': 'contact-1', 'amount_minor': 100000, 'base_amount_minor': 100000},
        {'contact_id': 'contact-2', 'amount_minor': 100000, 'base_amount_minor': 100000},
      ]);
    });

    test('updateSplitExpense forwards empty splits when converting back to regular expense', () async {
      when(
        client.updateSplitExpense(
          id: 'tx-1',
          walletId: 'wallet-1',
          categoryId: 'cat-1',
          transactedAt: transactedAt,
          incurredAt: incurredAt,
          myAmountMinor: 300000,
          currencyCode: 'VND',
          exchangeRate: 1.0,
          baseMyAmountMinor: 300000,
          title: null,
          description: null,
          note: null,
          splits: const [],
        ),
      ).thenAnswer((_) async => expenseDto.copyWith(amountMinor: 300000, baseAmountMinor: 300000, groupId: null));

      final result = await repository
          .updateSplitExpense(
            id: 'tx-1',
            transactedAt: transactedAt,
            incurredAt: incurredAt,
            walletId: 'wallet-1',
            categoryId: 'cat-1',
            myAmountMinor: 300000,
            currencyCode: 'VND',
            baseMyAmountMinor: 300000,
            splits: const [],
          )
          .run();

      expect(result.isRight(), isTrue);
    });

    test('deleteSplitExpense delegates and maps settled exception to TransactionSplitSettledFailure', () async {
      when(client.deleteSplitExpense('tx-1')).thenAnswer((_) async {});
      final ok = await repository.deleteSplitExpense('tx-1').run();
      expect(ok.isRight(), isTrue);

      when(
        client.deleteSplitExpense('tx-2'),
      ).thenThrow(const DatabaseException('Cannot delete a split bill that already has recorded settlements.'));
      final failed = await repository.deleteSplitExpense('tx-2').run();
      final failure = failed.fold((f) => f, (_) => null);
      expect(failure, isA<TransactionSplitSettledFailure>());
      expect(failure?.type, FailureType.custom);
    });

    test('parses embedded transaction_contacts and syncs tagged contacts on create/update', () async {
      final parsed = TransactionDto.fromJson({
        'id': 'tx-tag',
        'ledger_id': 'ledger-1',
        'type': 'expense',
        'transacted_at': transactedAt.toIso8601String(),
        'incurred_at': incurredAt.toIso8601String(),
        'wallet_id': 'wallet-1',
        'amount_minor': 100000,
        'currency_code': 'VND',
        'exchange_rate': 1,
        'base_amount_minor': 100000,
        'category_id': 'cat-1',
        'created_by': 'uid-123',
        'created_at': transactedAt.toIso8601String(),
        'updated_at': transactedAt.toIso8601String(),
        'transaction_contacts': [
          {'contact_id': 'c-1'},
          {'contact_id': 'c-2'},
        ],
      });
      expect(parsed.toDomain().contactIds, ['c-1', 'c-2']);

      when(client.create(any)).thenAnswer((_) async => expenseDto);
      when(
        client.setTransactionContacts(transactionId: expenseDto.id, contactIds: ['c-1', 'c-2']),
      ).thenAnswer((_) async {});

      final created = await repository
          .create(
            ledgerId: 'ledger-1',
            type: TransactionType.expense,
            transactedAt: transactedAt,
            walletId: 'wallet-1',
            amountMinor: 150000,
            currencyCode: 'VND',
            baseAmountMinor: 150000,
            categoryId: 'cat-1',
            contactIds: const [' c-1 ', 'c-2', 'c-1'],
          )
          .run();

      expect(created.fold((_) => const <String>[], (t) => t.contactIds), ['c-1', 'c-2']);
      verify(client.setTransactionContacts(transactionId: expenseDto.id, contactIds: ['c-1', 'c-2'])).called(1);

      when(
        client.update(id: 'tx-1', request: anyNamed('request')),
      ).thenAnswer((_) async => expenseDto.copyWith(contactIds: const ['c-1']));
      when(client.setTransactionContacts(transactionId: 'tx-1', contactIds: const [])).thenAnswer((_) async {});

      final cleared = await repository
          .update(
            id: 'tx-1',
            type: TransactionType.transfer,
            transactedAt: transactedAt,
            walletId: 'wallet-1',
            amountMinor: 150000,
            currencyCode: 'VND',
            baseAmountMinor: 150000,
            destinationWalletId: 'wallet-2',
            destinationAmountMinor: 150000,
            destinationCurrencyCode: 'VND',
            contactIds: const ['c-1'],
          )
          .run();

      expect(cleared.fold((_) => null, (t) => t.contactIds), isEmpty);
      verify(client.setTransactionContacts(transactionId: 'tx-1', contactIds: const [])).called(1);
    });
  });
}
