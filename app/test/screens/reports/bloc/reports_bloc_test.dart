import 'package:app/base/base.dart';
import 'package:app/screens/ledger/models/models.dart';
import 'package:app/screens/reports/bloc/reports_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  final timestamp = DateTime.utc(2026, 12, 1);
  final currentMonth = LedgerMonth.current();
  final previousMonth = currentMonth.previous;

  final walletIncluded = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-1',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 1000000,
    currentBalanceMinor: 1500000,
    sortOrder: 1,
    isArchived: false,
    includeInTotal: true,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  final walletExcluded = Wallet(
    id: 'wallet-2',
    ownerId: 'uid-1',
    name: 'Tiết kiệm',
    type: WalletType.savings,
    currencyCode: 'VND',
    openingBalanceMinor: 5000000,
    currentBalanceMinor: 5000000,
    sortOrder: 2,
    isArchived: false,
    includeInTotal: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  final sampleTransaction = Transaction(
    id: 'tx-1',
    ledgerId: 'ledger-1',
    type: TransactionType.income,
    transactedAt: currentMonth.startAt.add(const Duration(days: 2)),
    incurredAt: currentMonth.startAt.add(const Duration(days: 2)),
    walletId: walletIncluded.id,
    amountMinor: 500000,
    currencyCode: 'VND',
    exchangeRate: 1.0,
    baseAmountMinor: 500000,
    createdBy: 'uid-1',
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  late MockWalletRepository walletRepository;
  late MockTransactionRepository transactionRepository;

  setUp(() {
    walletRepository = MockWalletRepository();
    transactionRepository = MockTransactionRepository();
  });

  blocTest<ReportsBloc, ReportsState>(
    'loads wallets and transactions on started',
    build: () {
      when(walletRepository.getAll()).thenReturn(TaskEither.right([walletIncluded, walletExcluded]));
      when(
        transactionRepository.getAll(
          startAt: anyNamed('startAt'),
          endAt: anyNamed('endAt'),
          dateBasis: anyNamed('dateBasis'),
        ),
      ).thenReturn(TaskEither.right([sampleTransaction]));
      return ReportsBloc(walletRepository, transactionRepository);
    },
    act: (bloc) => bloc.add(const ReportsEvent.started()),
    expect: () => [
      ReportsState(status: AppStatus.loading, activeOperation: ReportsOperation.load, selectedMonth: currentMonth),
      ReportsState(
        status: AppStatus.success,
        activeOperation: ReportsOperation.load,
        selectedMonth: currentMonth,
        wallets: [walletIncluded, walletExcluded],
        transactionsFromStart: [sampleTransaction],
      ),
    ],
    verify: (bloc) {
      expect(bloc.state.includedWalletIds, {walletIncluded.id});
      expect(bloc.state.includedWalletCount, 1);
      expect(bloc.state.excludedWalletCount, 1);
      expect(bloc.state.walletRows.first.openingBalanceMinor, 1000000);
      expect(bloc.state.walletRows.first.closingBalanceMinor, 1500000);
      verify(
        transactionRepository.getAll(
          startAt: currentMonth.startAt,
          endAt: anyNamed('endAt'),
          dateBasis: TransactionDateBasis.incurredAt,
        ),
      ).called(1);
    },
  );

  blocTest<ReportsBloc, ReportsState>(
    'maps failure to AppError and clears stale error on retry',
    build: () {
      var attempt = 0;
      when(walletRepository.getAll()).thenAnswer((_) {
        attempt++;
        if (attempt == 1) {
          return TaskEither.left(const WalletDefaultFailure(type: FailureType.network));
        }
        return TaskEither.right([walletIncluded]);
      });
      when(
        transactionRepository.getAll(
          startAt: anyNamed('startAt'),
          endAt: anyNamed('endAt'),
          dateBasis: anyNamed('dateBasis'),
        ),
      ).thenReturn(TaskEither.right(const <Transaction>[]));
      return ReportsBloc(walletRepository, transactionRepository);
    },
    act: (bloc) async {
      final failed = bloc.stream.firstWhere((state) => state.isFailure);
      bloc.add(const ReportsEvent.started());
      await failed;
      bloc.add(const ReportsEvent.retryRequested());
    },
    expect: () => [
      ReportsState(status: AppStatus.loading, activeOperation: ReportsOperation.load, selectedMonth: currentMonth),
      ReportsState(
        status: AppStatus.failure,
        error: const AppError(FailureType.network),
        activeOperation: ReportsOperation.load,
        selectedMonth: currentMonth,
      ),
      ReportsState(status: AppStatus.loading, activeOperation: ReportsOperation.load, selectedMonth: currentMonth),
      ReportsState(
        status: AppStatus.success,
        activeOperation: ReportsOperation.load,
        selectedMonth: currentMonth,
        wallets: [walletIncluded],
      ),
    ],
  );

  blocTest<ReportsBloc, ReportsState>(
    'switches month and reloads period balances',
    build: () {
      when(walletRepository.getAll()).thenReturn(TaskEither.right([walletIncluded]));
      when(
        transactionRepository.getAll(
          startAt: anyNamed('startAt'),
          endAt: anyNamed('endAt'),
          dateBasis: anyNamed('dateBasis'),
        ),
      ).thenReturn(TaskEither.right([sampleTransaction]));
      return ReportsBloc(walletRepository, transactionRepository);
    },
    seed: () => ReportsState(
      status: AppStatus.success,
      selectedMonth: currentMonth,
      wallets: [walletIncluded],
      transactionsFromStart: [sampleTransaction],
    ),
    act: (bloc) => bloc.add(ReportsEvent.monthChanged(previousMonth)),
    expect: () => [
      ReportsState(
        status: AppStatus.loading,
        activeOperation: ReportsOperation.changeMonth,
        selectedMonth: previousMonth,
        wallets: [walletIncluded],
        transactionsFromStart: [sampleTransaction],
      ),
      ReportsState(
        status: AppStatus.success,
        activeOperation: ReportsOperation.changeMonth,
        selectedMonth: previousMonth,
        wallets: [walletIncluded],
        transactionsFromStart: [sampleTransaction],
      ),
    ],
    verify: (bloc) {
      expect(bloc.state.walletRows.single.openingBalanceMinor, 1000000);
      expect(bloc.state.walletRows.single.closingBalanceMinor, 1000000);
    },
  );

  blocTest<ReportsBloc, ReportsState>(
    'toggles report-local wallet inclusion overrides and resets back to defaults',
    build: () => ReportsBloc(walletRepository, transactionRepository),
    seed: () =>
        ReportsState(status: AppStatus.success, selectedMonth: currentMonth, wallets: [walletIncluded, walletExcluded]),
    act: (bloc) {
      bloc
        ..add(ReportsEvent.walletInclusionToggled(walletExcluded.id))
        ..add(ReportsEvent.walletInclusionToggled(walletIncluded.id))
        ..add(const ReportsEvent.walletInclusionReset());
    },
    expect: () => [
      ReportsState(
        status: AppStatus.success,
        selectedMonth: currentMonth,
        wallets: [walletIncluded, walletExcluded],
        walletInclusionOverrides: {walletExcluded.id: true},
      ),
      ReportsState(
        status: AppStatus.success,
        selectedMonth: currentMonth,
        wallets: [walletIncluded, walletExcluded],
        walletInclusionOverrides: {walletExcluded.id: true, walletIncluded.id: false},
      ),
      ReportsState(status: AppStatus.success, selectedMonth: currentMonth, wallets: [walletIncluded, walletExcluded]),
    ],
  );
}
