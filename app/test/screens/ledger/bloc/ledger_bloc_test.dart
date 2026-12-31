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
  late MockContactRepository contactRepo;
  late MockDebtRepository debtRepo;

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
    contactRepo = MockContactRepository();
    debtRepo = MockDebtRepository();
    when(contactRepo.getAll()).thenReturn(TaskEither.right(const <Contact>[]));
  });

  LedgerBloc buildBloc() => LedgerBloc(ledgerRepo, categoryRepo, walletRepo, transactionRepo, contactRepo, debtRepo);

  test('defaults selectedMonth to the current local calendar month and dateBasis to incurredAt', () {
    final bloc = buildBloc();
    addTearDown(bloc.close);

    expect(bloc.state.selectedMonth, LedgerMonth.current());
    expect(bloc.state.dateBasis, TransactionDateBasis.incurredAt);
    expect(bloc.state.showAllLedgers, isTrue);
  });

  blocTest<LedgerBloc, LedgerState>(
    'started loads ledgers, categories, wallets, and current-month transactions in all-ledgers mode by default',
    build: () {
      when(ledgerRepo.getAll()).thenReturn(TaskEither.right([ledger1]));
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
    act: (bloc) => bloc.add(const LedgerEvent.started(initialMonth: dec2026)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.load)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.showAllLedgers, 'showAllLedgers', isTrue)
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
      showAllLedgers: false,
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
      showAllLedgers: false,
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
      showAllLedgers: false,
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

  blocTest<LedgerBloc, LedgerState>(
    'contactCreated adds created contact sorted by name',
    build: () {
      final bob = Contact(
        id: 'c-2',
        ownerId: 'uid-1',
        name: 'Bình',
        isArchived: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      when(contactRepo.create(name: 'Bình')).thenReturn(TaskEither.right(bob));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      contacts: [
        Contact(
          id: 'c-1',
          ownerId: 'uid-1',
          name: 'Cường',
          isArchived: false,
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      ],
    ),
    act: (bloc) => bloc.add(const LedgerEvent.contactCreated(name: 'Bình')),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.createContact)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.success).having(
        (s) => s.contacts.map((c) => c.name).toList(),
        'contactNames',
        ['Bình', 'Cường'],
      ),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'splitParticipantsRequested loads linked participants cleanly',
    build: () {
      const participants = [
        SplitExpenseParticipant(
          debtId: 'd-1',
          contactId: 'c-1',
          contactName: 'An',
          transactionId: 'tx-lend-1',
          amountMinor: 100000,
          remainingMinor: 100000,
          hasSettlements: false,
        ),
      ];
      when(transactionRepo.getSplitParticipants(expenseTx.id)).thenReturn(TaskEither.right(participants));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
    ),
    act: (bloc) => bloc.add(LedgerEvent.splitParticipantsRequested(expenseTx.id)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.isLoadingSplitParticipants, 'loading', isTrue)
          .having((s) => s.activeSplitTransactionId, 'txId', expenseTx.id)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.isLoadingSplitParticipants, 'loading', isFalse)
          .having((s) => s.activeSplitParticipants.length, 'count', 1)
          .having((s) => s.activeSplitParticipants.first.contactName, 'name', 'An'),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'splitExpenseCreated creates split bill and reloads wallets and transactions',
    build: () {
      final splitAnchor = expenseTx.copyWith(amountMinor: 100000, baseAmountMinor: 100000, groupId: 'grp-1');
      when(
        transactionRepo.createSplitExpense(
          ledgerId: ledger1.id,
          transactedAt: expenseTx.transactedAt,
          incurredAt: expenseTx.incurredAt,
          walletId: walletCash.id,
          categoryId: categoryFood.id,
          myAmountMinor: 100000,
          currencyCode: 'VND',
          exchangeRate: 1.0,
          baseMyAmountMinor: 100000,
          title: 'Lẩu nhóm',
          splits: const [SplitExpenseShareInput(contactId: 'c-1', amountMinor: 100000, baseAmountMinor: 100000)],
          description: 'Lẩu nhóm',
          note: null,
        ),
      ).thenReturn(TaskEither.right(splitAnchor));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([splitAnchor]));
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
      LedgerEvent.splitExpenseCreated(
        ledgerId: ledger1.id,
        transactedAt: expenseTx.transactedAt,
        incurredAt: expenseTx.incurredAt,
        walletId: walletCash.id,
        categoryId: categoryFood.id,
        myAmountMinor: 100000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseMyAmountMinor: 100000,
        title: 'Lẩu nhóm',
        splits: const [SplitExpenseShareInput(contactId: 'c-1', amountMinor: 100000, baseAmountMinor: 100000)],
        description: 'Lẩu nhóm',
      ),
    ),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.createSplitExpense)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.transactions.length, 'count', 1)
          .having((s) => s.transactions.first.groupId, 'groupId', 'grp-1')
          .having(
            (s) => s.lastCategoryIdFor(ledgerId: ledger1.id, type: TransactionType.expense),
            'lastCategoryId',
            categoryFood.id,
          )
          .having((s) => s.lastTransactedAt, 'lastTransactedAt', expenseTx.transactedAt)
          .having((s) => s.lastWalletId, 'lastWalletId', walletCash.id),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionCreated caches last category per ledger/type and last transactedAt',
    build: () {
      when(
        transactionRepo.create(
          ledgerId: ledger1.id,
          type: TransactionType.expense,
          transactedAt: expenseTx.transactedAt,
          incurredAt: expenseTx.incurredAt,
          walletId: walletCash.id,
          amountMinor: expenseTx.amountMinor,
          currencyCode: expenseTx.currencyCode,
          exchangeRate: expenseTx.exchangeRate,
          baseAmountMinor: expenseTx.baseAmountMinor,
          categoryId: categoryFood.id,
          contactIds: const <String>[],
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
        amountMinor: expenseTx.amountMinor,
        currencyCode: expenseTx.currencyCode,
        exchangeRate: expenseTx.exchangeRate,
        baseAmountMinor: expenseTx.baseAmountMinor,
        categoryId: categoryFood.id,
      ),
    ),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.createTransaction)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having(
            (s) => s.lastCategoryIdFor(ledgerId: ledger1.id, type: TransactionType.expense),
            'lastCategoryId',
            categoryFood.id,
          )
          .having((s) => s.lastTransactedAt, 'lastTransactedAt', expenseTx.transactedAt)
          .having((s) => s.lastWalletId, 'lastWalletId', walletCash.id),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'splitExpenseDeleted maps TransactionSplitSettledFailure and clears stale error on retry',
    build: () {
      var attempts = 0;
      when(transactionRepo.deleteSplitExpense(expenseTx.id)).thenAnswer((_) {
        attempts++;
        if (attempts == 1) {
          return TaskEither.left(const TransactionSplitSettledFailure());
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
      bloc.add(LedgerEvent.splitExpenseDeleted(expenseTx.id));
      await Future<void>.delayed(Duration.zero);
      bloc.add(LedgerEvent.splitExpenseDeleted(expenseTx.id));
    },
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.deleteSplitExpense)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.failure)
          .having((s) => s.error?.code, 'errorCode', TransactionSplitSettledFailure.failureCode),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.loading).having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.error, 'error', isNull)
          .having((s) => s.transactions, 'transactions', isEmpty),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'overviewLedgerSelected filters overview reports independently without changing ledger tab scope',
    build: buildBloc,
    seed: () {
      final ledger2 = Ledger(
        id: 'ledger-2',
        ownerId: 'uid-1',
        name: 'Work',
        baseCurrencyCode: 'USD',
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      final categoryWork = Category(
        id: 'cat-work',
        ledgerId: 'ledger-2',
        name: 'Travel',
        type: CategoryType.expense,
        sortOrder: 1,
        isSystem: false,
        isArchived: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      final workExpenseTx = expenseTx.copyWith(
        id: 'tx-work',
        ledgerId: 'ledger-2',
        categoryId: 'cat-work',
        currencyCode: 'USD',
        amountMinor: 5000,
        baseAmountMinor: 5000,
      );
      return LedgerState(
        status: AppStatus.success,
        selectedMonth: dec2026,
        ledgers: [ledger1, ledger2],
        selectedLedgerId: ledger1.id,
        showAllLedgers: false,
        allCategories: [categoryFood, categoryWork],
        recentTransactions: [expenseTx, workExpenseTx],
      );
    },
    act: (bloc) {
      bloc.add(const LedgerEvent.overviewLedgerSelected('ledger-2'));
      bloc.add(const LedgerEvent.overviewLedgerSelected(null));
    },
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.overviewLedgerId, 'overviewLedgerId', 'ledger-2')
          .having((s) => s.showAllLedgers, 'showAllLedgers', isFalse)
          .having((s) => s.selectedLedgerId, 'selectedLedgerId', ledger1.id)
          .having((s) => s.overviewSummaryCurrencyCode, 'overviewSummaryCurrencyCode', 'USD')
          .having((s) => s.overviewRecentTransactions.map((t) => t.id).toList(), 'txIds', ['tx-work'])
          .having((s) => s.overviewCategories.map((c) => c.id).toList(), 'catIds', ['cat-work']),
      isA<LedgerState>()
          .having((s) => s.overviewLedgerId, 'overviewLedgerId', isNull)
          .having((s) => s.showAllLedgers, 'showAllLedgers', isFalse)
          .having((s) => s.selectedLedgerId, 'selectedLedgerId', ledger1.id)
          .having((s) => s.overviewSummaryCurrencyCode, 'overviewSummaryCurrencyCode', isNull)
          .having((s) => s.overviewRecentTransactions.length, 'allTxCount', 2)
          .having((s) => s.overviewCategories.length, 'allCatCount', 2),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'searchQueryChanged filters monthly transactions and clears stale errors on retry',
    build: () {
      var attempts = 0;
      when(
        transactionRepo.getAll(
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
          searchQuery: 'phở',
        ),
      ).thenAnswer((_) {
        attempts++;
        if (attempts == 1) {
          return TaskEither.left(const TransactionDefaultFailure(type: FailureType.network));
        }
        return TaskEither.right([expenseTx]);
      });
      when(
        transactionRepo.getAll(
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
      showAllLedgers: true,
    ),
    act: (bloc) async {
      bloc.add(const LedgerEvent.searchQueryChanged('  phở  '));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LedgerEvent.searchQueryChanged(''));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LedgerEvent.searchQueryChanged('phở'));
    },
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.searchTransactions)
          .having((s) => s.searchQuery, 'searchQuery', 'phở')
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.failure)
          .having((s) => s.error?.type, 'errorType', FailureType.network),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.searchQuery, 'searchQuery', isEmpty)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.searchQuery, 'searchQuery', isEmpty)
          .having((s) => s.transactions, 'transactions', [expenseTx]),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.searchQuery, 'searchQuery', 'phở')
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.searchQuery, 'searchQuery', 'phở')
          .having((s) => s.error, 'error', isNull)
          .having((s) => s.transactions, 'transactions', [expenseTx]),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'monthChanged preserves active searchQuery for single-ledger view',
    build: () {
      final nov2026 = dec2026.previous;
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: nov2026.startAt,
          endAt: nov2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
          searchQuery: 'cà phê',
        ),
      ).thenReturn(TaskEither.right([expenseTx]));
      return buildBloc();
    },
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      showAllLedgers: false,
      searchQuery: 'cà phê',
    ),
    act: (bloc) => bloc.add(LedgerEvent.monthChanged(dec2026.previous)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.changeMonth)
          .having((s) => s.selectedMonth, 'month', dec2026.previous)
          .having((s) => s.searchQuery, 'searchQuery', 'cà phê'),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.searchQuery, 'searchQuery', 'cà phê')
          .having((s) => s.transactions, 'transactions', [expenseTx]),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'walletFilterChanged and categoryFilterChanged (including subcategories) filter transactions and filtersCleared resets all',
    build: () {
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
          walletId: walletCash.id,
        ),
      ).thenReturn(TaskEither.right([expenseTx]));
      when(
        transactionRepo.getByLedgerId(
          ledgerId: ledger1.id,
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
          walletId: walletCash.id,
          categoryIds: [categoryFood.id, 'cat-child-coffee'],
        ),
      ).thenReturn(TaskEither.right([expenseTx]));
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
    seed: () {
      final childCoffee = Category(
        id: 'cat-child-coffee',
        ledgerId: ledger1.id,
        parentId: categoryFood.id,
        name: 'Cà phê',
        type: CategoryType.expense,
        sortOrder: 2,
        isSystem: false,
        isArchived: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      return LedgerState(
        status: AppStatus.success,
        selectedMonth: dec2026,
        ledgers: [ledger1],
        selectedLedgerId: ledger1.id,
        showAllLedgers: false,
        categories: [categoryFood, childCoffee],
        wallets: [walletCash],
      );
    },
    act: (bloc) async {
      bloc.add(LedgerEvent.walletFilterChanged(walletCash.id));
      await Future<void>.delayed(Duration.zero);
      bloc.add(LedgerEvent.categoryFilterChanged(categoryFood.id));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LedgerEvent.filtersCleared());
    },
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.filterTransactions)
          .having((s) => s.selectedWalletId, 'walletId', walletCash.id),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.selectedWalletId, 'walletId', walletCash.id),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.selectedWalletId, 'walletId', walletCash.id)
          .having((s) => s.selectedCategoryId, 'categoryId', categoryFood.id),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.selectedCategoryId, 'categoryId', categoryFood.id),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.searchQuery, 'searchQuery', isEmpty)
          .having((s) => s.selectedWalletId, 'walletId', isNull)
          .having((s) => s.selectedCategoryId, 'categoryId', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.hasActiveFilters, 'hasActiveFilters', isFalse),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'lendingDebtCreated auto-creates "Không xác định" contact when no borrower is selected and creates receivable debt',
    build: () {
      final unknownContact = Contact(
        id: 'contact-unknown',
        ownerId: 'uid-1',
        name: 'Không xác định',
        isArchived: false,
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      final createdDebt = Debt(
        id: 'debt-1',
        ownerId: 'uid-1',
        contactId: unknownContact.id,
        direction: DebtDirection.receivable,
        title: 'Cho vay tiền nhà',
        currencyCode: 'VND',
        principalMinor: 500000,
        remainingMinor: 500000,
        status: DebtStatus.open,
        issuedAt: timestamp,
        createdAt: timestamp,
        updatedAt: timestamp,
      );
      when(contactRepo.create(name: 'Không xác định')).thenReturn(TaskEither.right(unknownContact));
      when(
        debtRepo.create(
          contactId: unknownContact.id,
          direction: DebtDirection.receivable,
          title: 'Cho vay tiền nhà',
          currencyCode: 'VND',
          principalMinor: 500000,
          issuedAt: timestamp,
          recordTransaction: true,
          ledgerId: ledger1.id,
          walletId: walletCash.id,
          exchangeRate: 1.0,
          baseAmountMinor: 500000,
          note: null,
        ),
      ).thenReturn(TaskEither.right(createdDebt));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getAll(
          startAt: anyNamed('startAt'),
          endAt: anyNamed('endAt'),
          dateBasis: anyNamed('dateBasis'),
          searchQuery: anyNamed('searchQuery'),
          walletId: anyNamed('walletId'),
          categoryIds: anyNamed('categoryIds'),
        ),
      ).thenReturn(TaskEither.right(const <Transaction>[]));
      return buildBloc();
    },
    act: (bloc) => bloc.add(
      LedgerEvent.lendingDebtCreated(
        ledgerId: ledger1.id,
        walletId: walletCash.id,
        transactedAt: timestamp,
        amountMinor: 500000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 500000,
        title: 'Cho vay tiền nhà',
      ),
    ),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.createLendingDebt),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.contacts.map((c) => c.name), 'contacts', contains('Không xác định')),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionMovedToTopOfDay advances timestamp 1 second past latest entry in same day and reloads',
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      wallets: [walletCash],
      categories: [categoryFood],
      transactions: [
        expenseTx.copyWith(
          id: 'tx-latest',
          transactedAt: DateTime(2026, 12, 20, 18, 30, 10),
          incurredAt: DateTime(2026, 12, 20, 18, 30, 10),
        ),
        expenseTx,
      ],
    ),
    build: () {
      final expectedTime = DateTime(2026, 12, 20, 18, 30, 11);
      final movedTx = expenseTx.copyWith(transactedAt: expectedTime, incurredAt: expectedTime);
      when(
        transactionRepo.update(
          id: expenseTx.id,
          type: expenseTx.type,
          transactedAt: expectedTime,
          incurredAt: expectedTime,
          walletId: expenseTx.walletId,
          amountMinor: expenseTx.amountMinor,
          currencyCode: expenseTx.currencyCode,
          exchangeRate: expenseTx.exchangeRate,
          baseAmountMinor: expenseTx.baseAmountMinor,
          categoryId: expenseTx.categoryId,
          destinationWalletId: expenseTx.destinationWalletId,
          destinationAmountMinor: expenseTx.destinationAmountMinor,
          destinationCurrencyCode: expenseTx.destinationCurrencyCode,
          description: expenseTx.description,
          note: expenseTx.note,
          contactIds: expenseTx.contactIds,
          reminderAt: expenseTx.reminderAt,
          reminderTitle: expenseTx.reminderTitle,
        ),
      ).thenReturn(TaskEither.right(movedTx));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getAll(
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(
        TaskEither.right([
          movedTx,
          expenseTx.copyWith(
            id: 'tx-latest',
            transactedAt: DateTime(2026, 12, 20, 18, 30, 10),
            incurredAt: DateTime(2026, 12, 20, 18, 30, 10),
          ),
        ]),
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(LedgerEvent.transactionMovedToTopOfDay(expenseTx)),
    expect: () => [
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.loading)
          .having((s) => s.activeOperation, 'op', LedgerOperation.updateTransaction)
          .having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.success)
          .having((s) => s.transactions.first.id, 'top tx id', expenseTx.id)
          .having((s) => s.transactions.first.incurredAt, 'top tx time', DateTime(2026, 12, 20, 18, 30, 11)),
    ],
  );

  blocTest<LedgerBloc, LedgerState>(
    'transactionMovedToTopOfDay emits failure with mapped AppError when update fails and clears stale error on retry',
    seed: () => LedgerState(
      status: AppStatus.success,
      selectedMonth: dec2026,
      ledgers: [ledger1],
      selectedLedgerId: ledger1.id,
      wallets: [walletCash],
      categories: [categoryFood],
      transactions: [
        expenseTx.copyWith(
          id: 'tx-latest',
          transactedAt: DateTime(2026, 12, 20, 18, 30, 10),
          incurredAt: DateTime(2026, 12, 20, 18, 30, 10),
        ),
        expenseTx,
      ],
    ),
    build: () {
      var attempts = 0;
      final expectedTime = DateTime(2026, 12, 20, 18, 30, 11);
      final movedTx = expenseTx.copyWith(transactedAt: expectedTime, incurredAt: expectedTime);
      when(
        transactionRepo.update(
          id: anyNamed('id'),
          type: anyNamed('type'),
          transactedAt: anyNamed('transactedAt'),
          incurredAt: anyNamed('incurredAt'),
          walletId: anyNamed('walletId'),
          amountMinor: anyNamed('amountMinor'),
          currencyCode: anyNamed('currencyCode'),
          exchangeRate: anyNamed('exchangeRate'),
          baseAmountMinor: anyNamed('baseAmountMinor'),
          categoryId: anyNamed('categoryId'),
          destinationWalletId: anyNamed('destinationWalletId'),
          destinationAmountMinor: anyNamed('destinationAmountMinor'),
          destinationCurrencyCode: anyNamed('destinationCurrencyCode'),
          description: anyNamed('description'),
          note: anyNamed('note'),
          contactIds: anyNamed('contactIds'),
          reminderAt: anyNamed('reminderAt'),
          reminderTitle: anyNamed('reminderTitle'),
        ),
      ).thenAnswer((_) {
        attempts++;
        if (attempts == 1) {
          return TaskEither.left(const TransactionArchivedCategoryFailure());
        }
        return TaskEither.right(movedTx);
      });
      when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
      when(
        transactionRepo.getAll(
          startAt: dec2026.startAt,
          endAt: dec2026.endAt,
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).thenReturn(TaskEither.right([movedTx]));
      return buildBloc();
    },
    act: (bloc) async {
      final event = LedgerEvent.transactionMovedToTopOfDay(expenseTx);
      bloc.add(event);
      await Future<void>.delayed(Duration.zero);
      bloc.add(event);
    },
    expect: () => [
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.loading).having((s) => s.error, 'error', isNull),
      isA<LedgerState>()
          .having((s) => s.status, 'status', AppStatus.failure)
          .having((s) => s.error?.code, 'errorCode', TransactionArchivedCategoryFailure.failureCode),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.loading).having((s) => s.error, 'error', isNull),
      isA<LedgerState>().having((s) => s.status, 'status', AppStatus.success).having((s) => s.error, 'error', isNull),
    ],
  );
}
