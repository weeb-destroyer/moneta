import 'package:app/base/base.dart';
import 'package:app/screens/ledger/bloc/ledger_bloc.dart';
import 'package:app/screens/ledger/models/models.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  late MockLedgerRepository ledgerRepo;
  late MockCategoryRepository categoryRepo;
  late MockWalletRepository walletRepo;
  late MockTransactionRepository transactionRepo;

  final timestamp = DateTime.utc(2026, 12, 20, 9);
  const dec2026 = LedgerMonth(year: 2026, month: 12);
  const nov2026 = LedgerMonth(year: 2026, month: 11);

  final ledger1 = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-1',
    name: 'Sổ cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final walletCash = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-1',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 1000000,
    currentBalanceMinor: 850000,
    sortOrder: 1,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final categoryFood = Category(
    id: 'cat-1',
    ledgerId: 'ledger-1',
    name: 'Ăn uống',
    type: CategoryType.expense,
    sortOrder: 1,
    isSystem: true,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final expenseTx = Transaction(
    id: 'tx-1',
    ledgerId: 'ledger-1',
    type: TransactionType.expense,
    transactedAt: DateTime(2026, 12, 20, 12),
    incurredAt: DateTime(2026, 12, 20, 12),
    walletId: 'wallet-1',
    amountMinor: 150000,
    currencyCode: 'VND',
    exchangeRate: 1.0,
    baseAmountMinor: 150000,
    categoryId: 'cat-1',
    note: 'Cơm trưa',
    createdBy: 'uid-1',
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final incomeTx = Transaction(
    id: 'tx-2',
    ledgerId: 'ledger-1',
    type: TransactionType.income,
    transactedAt: DateTime(2026, 12, 5, 9),
    incurredAt: DateTime(2026, 12, 5, 9),
    walletId: 'wallet-1',
    amountMinor: 5000000,
    currencyCode: 'VND',
    exchangeRate: 1.0,
    baseAmountMinor: 5000000,
    categoryId: 'cat-income',
    createdBy: 'uid-1',
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  setUp(() {
    ledgerRepo = MockLedgerRepository();
    categoryRepo = MockCategoryRepository();
    walletRepo = MockWalletRepository();
    transactionRepo = MockTransactionRepository();
  });

  LedgerBloc buildBloc() => LedgerBloc(ledgerRepo, categoryRepo, walletRepo, transactionRepo);

  test('defaults selectedMonth to the current local calendar month and dateBasis to incurredAt', () {
    final bloc = buildBloc();
    addTearDown(bloc.close);

    expect(bloc.state.selectedMonth, LedgerMonth.current());
    expect(bloc.state.dateBasis, TransactionDateBasis.incurredAt);
  });

  blocTest<LedgerBloc, LedgerState>(
    'started loads ledgers, categories, wallets, and current-month transactions',
    build: () {
      when(ledgerRepo.getAll()).thenReturn(TaskEither.right([ledger1]));
      when(categoryRepo.getByLedgerId(ledger1.id)).thenReturn(TaskEither.right([categoryFood]));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([expenseTx, incomeTx]));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LedgerEvent.started(initialMonth: dec2026)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.load)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.selectedLedgerId, 'selectedLedgerId', ledger1.id)
          .having((s) => s.selectedMonth, 'selectedMonth', dec2026)
          .having((s) => s.transactions, 'transactions', [expenseTx, incomeTx])
          .having((s) => s.totalIncomeBaseMinor, 'income', 5000000)
          .having((s) => s.totalExpenseBaseMinor, 'expense', 150000)
          .having((s) => s.netBaseMinor, 'net', 4850000),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'ledgerSelected(null) enables all-ledgers mode and loads all categories, wallets, and transactions',
    build: () {
      when(categoryRepo.getAll()).thenReturn(TaskEither.right([categoryFood]));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getAll(
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([expenseTx, incomeTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
      transactions: [expenseTx],
    ),
    act: (bloc) => bloc.add(const LedgerEvent.ledgerSelected(null)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.showAllLedgers, 'showAllLedgers', isTrue)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.showAllLedgers, 'showAllLedgers', isTrue)
          .having((s) => s.transactions, 'transactions', [expenseTx, incomeTx]),
    ],
    verify: (_) {
      verify(categoryRepo.getAll()).called(1);
      verify(walletRepo.getAll()).called(1);
      verify(
        transactionRepo.getAll(
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).called(1);
    },
  );

  blocTest<LedgerBloc, LedgerState>(
    'monthChanged queries only the newly selected month range',
    build: () {
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: nov2026.startAt,
          endAt: nov2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right(const <Transaction>[]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
      transactions: [expenseTx],
    ),
    act: (bloc) => bloc.add(const LedgerEvent.monthChanged(nov2026)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.selectedMonth, 'selectedMonth', nov2026)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.selectedMonth, 'selectedMonth', nov2026)
          .having((s) => s.transactions, 'transactions', isEmpty),
    ],
    verify: (_) {
      verify(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: nov2026.startAt,
          endAt: nov2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).called(1);
    },
  );

  blocTest<LedgerBloc, LedgerState>(
    'dateBasisChanged reloads transactions using the newly selected date basis',
    build: () {
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.transactedAt,
        ),
      ).thenReturn(TaskEither.right([incomeTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
      transactions: [expenseTx],
    ),
    act: (bloc) => bloc.add(const LedgerEvent.dateBasisChanged(TransactionDateBasis.transactedAt)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.changeDateBasis)
          .having((s) => s.dateBasis, 'dateBasis', TransactionDateBasis.transactedAt)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.dateBasis, 'dateBasis', TransactionDateBasis.transactedAt)
          .having((s) => s.transactions, 'transactions', [incomeTx]),
    ],
    verify: (_) {
      verify(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.transactedAt,
        ),
      ).called(1);
    },
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionCreated persists entry and refreshes wallets and active month transactions',
    build: () {
      when(
        transactionRepo.create(
          ledgerId: ledger1.id,
          type: TransactionType.expense,
          transactedAt: expenseTx.transactedAt,
          incurredAt: expenseTx.incurredAt,
          walletId: walletCash.id,
          amountMinor: 150000,
          currencyCode: 'VND',
          exchangeRate: 1.0,
          baseAmountMinor: 150000,
          categoryId: categoryFood.id,
          destinationWalletId: null,
          destinationAmountMinor: null,
          destinationCurrencyCode: null,
          description: 'Ăn trưa nhóm',
          note: 'Cơm trưa',
        ),
      ).thenReturn(TaskEither.right(expenseTx));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([expenseTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
    ),
    act: (bloc) => bloc.add(
      LedgerEvent.transactionCreated(
        ledgerId: ledger1.id,
        type: TransactionType.expense,
        transactedAt: expenseTx.transactedAt,
        incurredAt: expenseTx.incurredAt,
        walletId: walletCash.id,
        amountMinor: 150000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 150000,
        categoryId: categoryFood.id,
        description: 'Ăn trưa nhóm',
        note: 'Cơm trưa',
      ),
    ),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.createTransaction)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.success).having(
        (s) => s.transactions,
        'transactions',
        [expenseTx],
      ),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionCreated emits failure with mapped AppError and clears stale error on retry',
    build: () {
      var attempts = 0;
      when(
        transactionRepo.create(
          ledgerId: ledger1.id,
          type: TransactionType.expense,
          transactedAt: expenseTx.transactedAt,
          incurredAt: expenseTx.incurredAt,
          walletId: walletCash.id,
          amountMinor: 150000,
          currencyCode: 'VND',
          exchangeRate: 1.0,
          baseAmountMinor: 150000,
          categoryId: categoryFood.id,
          destinationWalletId: null,
          destinationAmountMinor: null,
          destinationCurrencyCode: null,
          description: null,
          note: null,
        ),
      ).thenAnswer((_) {
        attempts++;
        if (attempts == 1) {
          return TaskEither.left(const TransactionArchivedWalletFailure());
        }
        return TaskEither.right(expenseTx);
      });
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([expenseTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
    ),
    act: (bloc) async {
      final event = LedgerEvent.transactionCreated(
        ledgerId: ledger1.id,
        type: TransactionType.expense,
        transactedAt: expenseTx.transactedAt,
        incurredAt: expenseTx.incurredAt,
        walletId: walletCash.id,
        amountMinor: 150000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 150000,
        categoryId: categoryFood.id,
      );
      bloc.add(event);
      await Future<void>.delayed(Duration.zero);
      bloc.add(event);
    },
    expect: () => [
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.loading).having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.failure)
          .having((s) => s.error?.code, 'errorCode', TransactionArchivedWalletFailure.failureCode),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.loading).having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.error, 'error', isNull)
          .having((s) => s.transactions, 'transactions', [expenseTx]),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionUpdated persists changes and refreshes wallets and active month transactions',
    build: () {
      final updatedTx = expenseTx.copyWith(amountMinor: 220000, baseAmountMinor: 220000, description: 'Cơm trưa mới');
      when(
        transactionRepo.update(
          id: expenseTx.id,
          type: TransactionType.expense,
          transactedAt: expenseTx.transactedAt,
          incurredAt: expenseTx.incurredAt,
          walletId: walletCash.id,
          amountMinor: 220000,
          currencyCode: 'VND',
          exchangeRate: 1.0,
          baseAmountMinor: 220000,
          categoryId: categoryFood.id,
          destinationWalletId: null,
          destinationAmountMinor: null,
          destinationCurrencyCode: null,
          description: 'Cơm trưa mới',
          note: 'Cơm trưa',
        ),
      ).thenReturn(TaskEither.right(updatedTx));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([updatedTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
      transactions: [expenseTx],
    ),
    act: (bloc) => bloc.add(
      LedgerEvent.transactionUpdated(
        id: expenseTx.id,
        type: TransactionType.expense,
        transactedAt: expenseTx.transactedAt,
        incurredAt: expenseTx.incurredAt,
        walletId: walletCash.id,
        amountMinor: 220000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 220000,
        categoryId: categoryFood.id,
        description: 'Cơm trưa mới',
        note: 'Cơm trưa',
      ),
    ),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.updateTransaction)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.transactions.single.amountMinor, 'amountMinor', 220000)
          .having((s) => s.transactions.single.description, 'description', 'Cơm trưa mới'),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionUpdated emits failure with mapped AppError and clears stale error on retry',
    build: () {
      var attempts = 0;
      when(
        transactionRepo.update(
          id: expenseTx.id,
          type: TransactionType.expense,
          transactedAt: expenseTx.transactedAt,
          incurredAt: expenseTx.incurredAt,
          walletId: walletCash.id,
          amountMinor: 150000,
          currencyCode: 'VND',
          exchangeRate: 1.0,
          baseAmountMinor: 150000,
          categoryId: categoryFood.id,
          destinationWalletId: null,
          destinationAmountMinor: null,
          destinationCurrencyCode: null,
          description: null,
          note: null,
        ),
      ).thenAnswer((_) {
        attempts++;
        if (attempts == 1) {
          return TaskEither.left(const TransactionArchivedCategoryFailure());
        }
        return TaskEither.right(expenseTx);
      });
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([expenseTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
      transactions: [expenseTx],
    ),
    act: (bloc) async {
      final event = LedgerEvent.transactionUpdated(
        id: expenseTx.id,
        type: TransactionType.expense,
        transactedAt: expenseTx.transactedAt,
        incurredAt: expenseTx.incurredAt,
        walletId: walletCash.id,
        amountMinor: 150000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 150000,
        categoryId: categoryFood.id,
      );
      bloc.add(event);
      await Future<void>.delayed(Duration.zero);
      bloc.add(event);
    },
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.updateTransaction)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.failure)
          .having((s) => s.error?.code, 'errorCode', TransactionArchivedCategoryFailure.failureCode),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.loading).having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.error, 'error', isNull)
          .having((s) => s.transactions, 'transactions', [expenseTx]),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionDeleted removes transaction and refreshes wallets and active month transactions',
    build: () {
      when(transactionRepo.delete(expenseTx.id)).thenReturn(TaskEither.right(unit));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([incomeTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
      transactions: [expenseTx, incomeTx],
    ),
    act: (bloc) => bloc.add(LedgerEvent.transactionDeleted(expenseTx.id)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.deleteTransaction)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.success).having(
        (s) => s.transactions,
        'transactions',
        [incomeTx],
      ),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionDeleted emits failure with mapped AppError and clears stale error on retry',
    build: () {
      var attempts = 0;
      when(transactionRepo.delete(expenseTx.id)).thenAnswer((_) {
        attempts++;
        if (attempts == 1) {
          return TaskEither.left(const TransactionDefaultFailure(type: FailureType.network));
        }
        return TaskEither.right(unit);
      });
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right(const <Transaction>[]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      categories: [categoryFood],
      wallets: [walletCash],
      transactions: [expenseTx],
    ),
    act: (bloc) async {
      bloc.add(LedgerEvent.transactionDeleted(expenseTx.id));
      await Future<void>.delayed(Duration.zero);
      bloc.add(LedgerEvent.transactionDeleted(expenseTx.id));
    },
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.deleteTransaction)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.failure)
          .having((s) => s.error?.type, 'errorType', FailureType.network),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.loading).having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.error, 'error', isNull)
          .having((s) => s.transactions, 'transactions', isEmpty),
    ],
  );
}
