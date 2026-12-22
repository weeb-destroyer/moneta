import 'package:app/base/base.dart';
import 'package:app/screens/loans/bloc/loans_bloc.dart';
import 'package:app/screens/loans/models/models.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  final timestamp = DateTime.utc(2026, 12, 22);
  final contactA = Contact(
    id: 'contact-a',
    ownerId: 'uid-123',
    name: 'Nguyễn Văn A',
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final ledger = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-123',
    name: 'Sổ cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final cashWallet = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-123',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 0,
    currentBalanceMinor: 5000000,
    sortOrder: 1,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final otherIncomeCategory = Category(
    id: 'cat-other-income',
    ledgerId: 'ledger-1',
    name: 'Khác',
    type: CategoryType.income,
    sortOrder: 4,
    isSystem: true,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final receivableDebt = Debt(
    id: 'debt-1',
    ownerId: 'uid-123',
    contactId: 'contact-a',
    direction: DebtDirection.receivable,
    title: 'Cho vay tiền nhà',
    currencyCode: 'VND',
    principalMinor: 2000000,
    remainingMinor: 2000000,
    issuedAt: timestamp,
    status: DebtStatus.open,
    originTransactionId: 'tx-1',
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final payableDebt = Debt(
    id: 'debt-2',
    ownerId: 'uid-123',
    contactId: 'contact-a',
    direction: DebtDirection.payable,
    title: 'Vay mua xe',
    currencyCode: 'VND',
    principalMinor: 1000000,
    remainingMinor: 500000,
    issuedAt: timestamp,
    status: DebtStatus.partial,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  late MockContactRepository contactRepo;
  late MockDebtRepository debtRepo;
  late MockLedgerRepository ledgerRepo;
  late MockWalletRepository walletRepo;
  late MockCategoryRepository categoryRepo;

  setUp(() {
    contactRepo = MockContactRepository();
    debtRepo = MockDebtRepository();
    ledgerRepo = MockLedgerRepository();
    walletRepo = MockWalletRepository();
    categoryRepo = MockCategoryRepository();
  });

  LoansBloc buildBloc() => LoansBloc(contactRepo, debtRepo, ledgerRepo, walletRepo, categoryRepo);

  blocTest<LoansBloc, LoansState>(
    'loads contacts, debts, ledgers, wallets, and categories on started',
    build: () {
      when(contactRepo.getAll()).thenReturn(TaskEither.right([contactA]));
      when(debtRepo.getAll()).thenReturn(TaskEither.right([receivableDebt, payableDebt]));
      when(ledgerRepo.getAll()).thenReturn(TaskEither.right([ledger]));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
      when(categoryRepo.getAll()).thenReturn(TaskEither.right([otherIncomeCategory]));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LoansEvent.started()),
    expect: () => [
      const LoansState(status: AppStatus.loading, activeOperation: LoansOperation.load),
      LoansState(
        status: AppStatus.success,
        activeOperation: LoansOperation.load,
        contacts: [contactA],
        debts: [receivableDebt, payableDebt],
        ledgers: [ledger],
        wallets: [cashWallet],
        categories: [otherIncomeCategory],
      ),
    ],
    verify: (bloc) {
      expect(bloc.state.totalReceivableMinor, 2000000);
      expect(bloc.state.totalPayableMinor, 500000);
      expect(bloc.state.netMinor, 1500000);
      expect(bloc.state.contactSummaries, hasLength(1));
      expect(bloc.state.contactSummaries.first.balancesByCurrency.single.netMinor, 1500000);
    },
  );

  blocTest<LoansBloc, LoansState>(
    'emits failure on network error and clears stale error on retry',
    build: () {
      var attempt = 0;
      when(contactRepo.getAll()).thenAnswer((_) {
        attempt++;
        return attempt == 1
            ? TaskEither.left(const ContactDefaultFailure(type: FailureType.network))
            : TaskEither.right([contactA]);
      });
      when(debtRepo.getAll()).thenReturn(TaskEither.right([receivableDebt]));
      when(ledgerRepo.getAll()).thenReturn(TaskEither.right([ledger]));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
      when(categoryRepo.getAll()).thenReturn(TaskEither.right([otherIncomeCategory]));
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const LoansEvent.started());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LoansEvent.retryRequested());
    },
    expect: () => [
      const LoansState(status: AppStatus.loading, activeOperation: LoansOperation.load),
      const LoansState(
        status: AppStatus.failure,
        activeOperation: LoansOperation.load,
        error: AppError(FailureType.network),
      ),
      const LoansState(status: AppStatus.loading, activeOperation: LoansOperation.load, error: null),
      LoansState(
        status: AppStatus.success,
        activeOperation: LoansOperation.load,
        contacts: [contactA],
        debts: [receivableDebt],
        ledgers: [ledger],
        wallets: [cashWallet],
        categories: [otherIncomeCategory],
      ),
    ],
  );

  blocTest<LoansBloc, LoansState>(
    'records a settlement with optional interest and refreshes wallets',
    build: () {
      final settledDebt = receivableDebt.copyWith(remainingMinor: 1000000, status: DebtStatus.partial);
      final updatedWallet = cashWallet.copyWith(currentBalanceMinor: 6050000);
      when(
        debtRepo.recordSettlement(
          debtId: receivableDebt.id,
          principalMinor: 1000000,
          interestMinor: 50000,
          settledAt: timestamp,
          note: 'Đợt 1',
          recordTransaction: true,
          ledgerId: ledger.id,
          walletId: cashWallet.id,
          interestCategoryId: otherIncomeCategory.id,
          basePrincipalMinor: 1000000,
          baseInterestMinor: 50000,
        ),
      ).thenReturn(TaskEither.right(settledDebt));
      when(walletRepo.getAll()).thenReturn(TaskEither.right([updatedWallet]));
      return buildBloc();
    },
    seed: () => LoansState(
      status: AppStatus.success,
      contacts: [contactA],
      debts: [receivableDebt],
      ledgers: [ledger],
      wallets: [cashWallet],
      categories: [otherIncomeCategory],
    ),
    act: (bloc) => bloc.add(
      LoansEvent.settlementRecorded(
        debtId: receivableDebt.id,
        principalMinor: 1000000,
        interestMinor: 50000,
        settledAt: timestamp,
        note: 'Đợt 1',
        recordTransaction: true,
        ledgerId: ledger.id,
        walletId: cashWallet.id,
        interestCategoryId: otherIncomeCategory.id,
      ),
    ),
    expect: () => [
      LoansState(
        status: AppStatus.loading,
        activeOperation: LoansOperation.recordSettlement,
        contacts: [contactA],
        debts: [receivableDebt],
        ledgers: [ledger],
        wallets: [cashWallet],
        categories: [otherIncomeCategory],
      ),
      LoansState(
        status: AppStatus.success,
        activeOperation: LoansOperation.recordSettlement,
        contacts: [contactA],
        debts: [receivableDebt.copyWith(remainingMinor: 1000000, status: DebtStatus.partial)],
        ledgers: [ledger],
        wallets: [cashWallet.copyWith(currentBalanceMinor: 6050000)],
        categories: [otherIncomeCategory],
      ),
    ],
  );

  blocTest<LoansBloc, LoansState>(
    'maps DebtExceedsRemainingFailure to AppError',
    build: () {
      when(
        debtRepo.recordSettlement(
          debtId: receivableDebt.id,
          principalMinor: 5000000,
          interestMinor: 0,
          settledAt: timestamp,
          note: null,
          recordTransaction: false,
          ledgerId: null,
          walletId: null,
          interestCategoryId: null,
          basePrincipalMinor: 5000000,
          baseInterestMinor: null,
        ),
      ).thenReturn(TaskEither.left(const DebtExceedsRemainingFailure()));
      return buildBloc();
    },
    seed: () => LoansState(status: AppStatus.success, debts: [receivableDebt]),
    act: (bloc) => bloc.add(
      LoansEvent.settlementRecorded(debtId: receivableDebt.id, principalMinor: 5000000, settledAt: timestamp),
    ),
    expect: () => [
      LoansState(status: AppStatus.loading, activeOperation: LoansOperation.recordSettlement, debts: [receivableDebt]),
      LoansState(
        status: AppStatus.failure,
        activeOperation: LoansOperation.recordSettlement,
        error: const AppError(FailureType.custom, code: DebtExceedsRemainingFailure.failureCode),
        debts: [receivableDebt],
      ),
    ],
  );

  blocTest<LoansBloc, LoansState>(
    'switches view mode and filters cleanly',
    build: buildBloc,
    seed: () => LoansState(status: AppStatus.success, contacts: [contactA], debts: [receivableDebt, payableDebt]),
    act: (bloc) {
      bloc.add(const LoansEvent.viewModeChanged(LoansViewMode.byContact));
      bloc.add(const LoansEvent.filterChanged(LoansFilter.receivable));
    },
    expect: () => [
      LoansState(
        status: AppStatus.success,
        contacts: [contactA],
        debts: [receivableDebt, payableDebt],
        viewMode: LoansViewMode.byContact,
      ),
      LoansState(
        status: AppStatus.success,
        contacts: [contactA],
        debts: [receivableDebt, payableDebt],
        viewMode: LoansViewMode.byContact,
        filter: LoansFilter.receivable,
      ),
    ],
    verify: (bloc) {
      expect(bloc.state.filteredDebts, [receivableDebt]);
    },
  );
}
