import 'package:app/base/base.dart';
import 'package:app/screens/workspace_settings/bloc/workspace_settings_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  final timestamp = DateTime.utc(2026, 12, 19);
  final personalLedger = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-123',
    name: 'Cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 32,
  );
  final salaryCategory = Category(
    id: 'cat-income',
    ledgerId: 'ledger-1',
    name: 'Lương thưởng',
    type: CategoryType.income,
    sortOrder: 1,
    isSystem: false,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 4,
  );
  final bonusSubcategory = Category(
    id: 'cat-income-sub',
    ledgerId: 'ledger-1',
    parentId: 'cat-income',
    name: 'Thưởng & Hoa hồng',
    type: CategoryType.income,
    sortOrder: 2,
    isSystem: false,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 2,
  );
  final foodCategory = Category(
    id: 'cat-expense',
    ledgerId: 'ledger-1',
    name: 'Ăn uống',
    type: CategoryType.expense,
    sortOrder: 1,
    isSystem: true,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 10,
  );
  final cashWallet = Wallet(
    id: 'wallet-1',
    ledgerId: 'ledger-1',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 0,
    currentBalanceMinor: 0,
    sortOrder: 1,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    icon: 'banknote',
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'loads existing ledgers, categories, and wallets on started',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      final categoryRepo = MockCategoryRepository();
      final walletRepo = MockWalletRepository();
      when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
      when(
        categoryRepo.getByLedgerId(personalLedger.id),
      ).thenReturn(TaskEither.right([salaryCategory, bonusSubcategory, foodCategory]));
      when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
      return WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo);
    },
    act: (bloc) => bloc.add(const WorkspaceSettingsEvent.started()),
    expect: () => [
      const WorkspaceSettingsState(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.load),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.load,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [salaryCategory, bonusSubcategory, foodCategory],
        wallets: [cashWallet],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'bootstraps a personal ledger when the user has none',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      final categoryRepo = MockCategoryRepository();
      final walletRepo = MockWalletRepository();
      var calls = 0;
      when(ledgerRepo.getAll()).thenAnswer((_) {
        calls++;
        return TaskEither.right(calls == 1 ? const <Ledger>[] : [personalLedger]);
      });
      when(ledgerRepo.bootstrapPersonalLedger()).thenReturn(TaskEither.right(personalLedger.id));
      when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
      when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
      return WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo);
    },
    act: (bloc) => bloc.add(const WorkspaceSettingsEvent.started()),
    expect: () => [
      const WorkspaceSettingsState(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.load),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.load,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
        wallets: [cashWallet],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'emits failure on network error and clears stale error on retry',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      final categoryRepo = MockCategoryRepository();
      final walletRepo = MockWalletRepository();
      when(ledgerRepo.getAll()).thenReturn(TaskEither.left(const LedgerDefaultFailure(type: FailureType.network)));
      return WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo);
    },
    act: (bloc) async {
      final failed = bloc.stream.firstWhere((state) => state.isFailure);
      bloc.add(const WorkspaceSettingsEvent.started());
      await failed;
      bloc.add(const WorkspaceSettingsEvent.retryRequested());
    },
    expect: () => [
      const WorkspaceSettingsState(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.load),
      const WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.load,
        error: AppError(FailureType.network),
      ),
      const WorkspaceSettingsState(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.load),
      const WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.load,
        error: AppError(FailureType.network),
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'filters grouped categories by CategoryFilter and aggregates subcategory transaction counts',
    build: () => WorkspaceSettingsBloc(MockLedgerRepository(), MockCategoryRepository(), MockWalletRepository()),
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [salaryCategory, bonusSubcategory, foodCategory],
      wallets: [cashWallet],
    ),
    act: (bloc) => bloc.add(const WorkspaceSettingsEvent.categoryFilterChanged(CategoryFilter.income)),
    verify: (bloc) {
      final groups = bloc.state.filteredCategoryGroups;
      expect(groups, hasLength(1));
      expect(groups.first.category.id, salaryCategory.id);
      expect(groups.first.subcategories, [bonusSubcategory]);
      expect(groups.first.totalTransactionCount, 6);
    },
  );

  final workLedger = Ledger(
    id: 'ledger-2',
    ownerId: 'uid-123',
    name: 'Công việc',
    baseCurrencyCode: 'USD',
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final renamedPersonalLedger = personalLedger.copyWith(name: 'Cá nhân 2026');
  final duplicatedLedger = Ledger(
    id: 'ledger-3',
    ownerId: 'uid-123',
    name: 'Cá nhân (Bản sao)',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'creates a ledger and appends it to state',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      when(
        ledgerRepo.create(name: workLedger.name, baseCurrencyCode: workLedger.baseCurrencyCode),
      ).thenReturn(TaskEither.right(workLedger));
      return WorkspaceSettingsBloc(ledgerRepo, MockCategoryRepository(), MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [foodCategory],
      wallets: [cashWallet],
    ),
    act: (bloc) => bloc.add(
      WorkspaceSettingsEvent.ledgerCreated(name: workLedger.name, baseCurrencyCode: workLedger.baseCurrencyCode),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.createLedger,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
        wallets: [cashWallet],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.createLedger,
        ledgers: [personalLedger, workLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
        wallets: [cashWallet],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'updates a ledger in place and clears stale error on success',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      when(
        ledgerRepo.update(
          id: personalLedger.id,
          name: renamedPersonalLedger.name,
          baseCurrencyCode: renamedPersonalLedger.baseCurrencyCode,
        ),
      ).thenReturn(TaskEither.right(renamedPersonalLedger));
      return WorkspaceSettingsBloc(ledgerRepo, MockCategoryRepository(), MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.failure,
      activeOperation: WorkspaceSettingsOperation.updateLedger,
      error: const AppError(FailureType.network),
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
    ),
    act: (bloc) => bloc.add(
      WorkspaceSettingsEvent.ledgerUpdated(
        id: personalLedger.id,
        name: renamedPersonalLedger.name,
        baseCurrencyCode: renamedPersonalLedger.baseCurrencyCode,
      ),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.updateLedger,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.updateLedger,
        ledgers: [renamedPersonalLedger],
        selectedLedgerId: personalLedger.id,
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'emits LEDGER_BASE_CURRENCY_LOCKED AppError when base currency update is rejected',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      when(
        ledgerRepo.update(id: personalLedger.id, name: personalLedger.name, baseCurrencyCode: 'USD'),
      ).thenReturn(TaskEither.left(const LedgerBaseCurrencyLockedFailure()));
      return WorkspaceSettingsBloc(ledgerRepo, MockCategoryRepository(), MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
    ),
    act: (bloc) => bloc.add(
      WorkspaceSettingsEvent.ledgerUpdated(id: personalLedger.id, name: personalLedger.name, baseCurrencyCode: 'USD'),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.updateLedger,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.updateLedger,
        error: const AppError(FailureType.custom, code: 'LEDGER_BASE_CURRENCY_LOCKED'),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'duplicates a ledger and appends the copy to state',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      when(
        ledgerRepo.duplicate(
          sourceLedgerId: personalLedger.id,
          name: duplicatedLedger.name,
          baseCurrencyCode: duplicatedLedger.baseCurrencyCode,
        ),
      ).thenReturn(TaskEither.right(duplicatedLedger));
      return WorkspaceSettingsBloc(ledgerRepo, MockCategoryRepository(), MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
    ),
    act: (bloc) => bloc.add(
      WorkspaceSettingsEvent.ledgerDuplicated(
        sourceLedgerId: personalLedger.id,
        name: duplicatedLedger.name,
        baseCurrencyCode: duplicatedLedger.baseCurrencyCode,
      ),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.duplicateLedger,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.duplicateLedger,
        ledgers: [personalLedger, duplicatedLedger],
        selectedLedgerId: personalLedger.id,
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'deletes a non-selected ledger without reloading categories or wallets',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      when(ledgerRepo.delete(workLedger.id)).thenReturn(TaskEither.right(unit));
      return WorkspaceSettingsBloc(ledgerRepo, MockCategoryRepository(), MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger, workLedger],
      selectedLedgerId: personalLedger.id,
      categories: [foodCategory],
      wallets: [cashWallet],
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.ledgerDeleted(workLedger.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.deleteLedger,
        ledgers: [personalLedger, workLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
        wallets: [cashWallet],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.deleteLedger,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
        wallets: [cashWallet],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'deletes the selected ledger and reloads categories and wallets for the next ledger',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      final categoryRepo = MockCategoryRepository();
      final walletRepo = MockWalletRepository();
      when(ledgerRepo.delete(personalLedger.id)).thenReturn(TaskEither.right(unit));
      when(categoryRepo.getByLedgerId(workLedger.id)).thenReturn(TaskEither.right([salaryCategory]));
      when(walletRepo.getByLedgerId(workLedger.id)).thenReturn(TaskEither.right(const <Wallet>[]));
      return WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo);
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger, workLedger],
      selectedLedgerId: personalLedger.id,
      categories: [foodCategory],
      wallets: [cashWallet],
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.ledgerDeleted(personalLedger.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.deleteLedger,
        ledgers: [personalLedger, workLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
        wallets: [cashWallet],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.deleteLedger,
        ledgers: [workLedger],
        selectedLedgerId: workLedger.id,
        categories: [salaryCategory],
        wallets: const <Wallet>[],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'rejects deleting the last remaining ledger without calling repository',
    build: () {
      final ledgerRepo = MockLedgerRepository();
      return WorkspaceSettingsBloc(ledgerRepo, MockCategoryRepository(), MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.ledgerDeleted(personalLedger.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.deleteLedger,
        error: const AppError(FailureType.custom, code: LedgerLastRemainingFailure.failureCode),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
    ],
  );
}
