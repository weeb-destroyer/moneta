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
    ownerId: 'uid-123',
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
      when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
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
      when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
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
      when(walletRepo.getAll()).thenReturn(TaskEither.right(const <Wallet>[]));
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

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'creates a category and appends it to state',
    build: () {
      final categoryRepo = MockCategoryRepository();
      final created = Category(
        id: 'cat-new',
        ledgerId: personalLedger.id,
        name: 'Du lịch',
        type: CategoryType.expense,
        sortOrder: 3,
        isSystem: false,
        isArchived: false,
        createdAt: timestamp,
        updatedAt: timestamp,
        color: '#0284C7',
      );
      when(
        categoryRepo.create(
          ledgerId: personalLedger.id,
          name: 'Du lịch',
          type: CategoryType.expense,
          parentId: null,
          color: '#0284C7',
          sortOrder: 3,
        ),
      ).thenReturn(TaskEither.right(created));
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [salaryCategory, bonusSubcategory],
    ),
    act: (bloc) => bloc.add(
      WorkspaceSettingsEvent.categoryCreated(
        ledgerId: personalLedger.id,
        name: 'Du lịch',
        type: CategoryType.expense,
        color: '#0284C7',
      ),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.createCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [salaryCategory, bonusSubcategory],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.createCategory,
        ledgers: [personalLedger.copyWith(categoryCount: 1)],
        selectedLedgerId: personalLedger.id,
        categories: [
          salaryCategory,
          bonusSubcategory,
          Category(
            id: 'cat-new',
            ledgerId: personalLedger.id,
            name: 'Du lịch',
            type: CategoryType.expense,
            sortOrder: 3,
            isSystem: false,
            isArchived: false,
            createdAt: timestamp,
            updatedAt: timestamp,
            color: '#0284C7',
          ),
        ],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'emits failure on categoryCreated error and clears stale error on retry',
    build: () {
      final categoryRepo = MockCategoryRepository();
      var calls = 0;
      when(
        categoryRepo.create(
          ledgerId: personalLedger.id,
          name: 'Du lịch',
          type: CategoryType.expense,
          parentId: null,
          color: null,
          sortOrder: 1,
        ),
      ).thenAnswer((_) {
        calls++;
        if (calls == 1) {
          return TaskEither.left(const CategoryDefaultFailure(type: FailureType.network));
        }
        return TaskEither.right(
          Category(
            id: 'cat-new',
            ledgerId: personalLedger.id,
            name: 'Du lịch',
            type: CategoryType.expense,
            sortOrder: 1,
            isSystem: false,
            isArchived: false,
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );
      });
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
    ),
    act: (bloc) async {
      final failed = bloc.stream.firstWhere((state) => state.isFailure);
      bloc.add(
        WorkspaceSettingsEvent.categoryCreated(
          ledgerId: personalLedger.id,
          name: 'Du lịch',
          type: CategoryType.expense,
        ),
      );
      await failed;
      bloc.add(
        WorkspaceSettingsEvent.categoryCreated(
          ledgerId: personalLedger.id,
          name: 'Du lịch',
          type: CategoryType.expense,
        ),
      );
    },
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.createCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.createCategory,
        error: const AppError(FailureType.network),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.createCategory,
        error: null,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.createCategory,
        error: null,
        ledgers: [personalLedger.copyWith(categoryCount: 1)],
        selectedLedgerId: personalLedger.id,
        categories: [
          Category(
            id: 'cat-new',
            ledgerId: personalLedger.id,
            name: 'Du lịch',
            type: CategoryType.expense,
            sortOrder: 1,
            isSystem: false,
            isArchived: false,
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        ],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'updates a category and replaces it in state',
    build: () {
      final categoryRepo = MockCategoryRepository();
      final updated = foodCategory.copyWith(name: 'Ăn uống & Cafe', color: '#EA580C');
      when(
        categoryRepo.update(
          id: foodCategory.id,
          name: 'Ăn uống & Cafe',
          type: CategoryType.expense,
          parentId: null,
          color: '#EA580C',
        ),
      ).thenReturn(TaskEither.right(updated));
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [foodCategory],
    ),
    act: (bloc) => bloc.add(
      WorkspaceSettingsEvent.categoryUpdated(
        id: foodCategory.id,
        name: 'Ăn uống & Cafe',
        type: CategoryType.expense,
        color: '#EA580C',
      ),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.updateCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.updateCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory.copyWith(name: 'Ăn uống & Cafe', color: '#EA580C')],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'emits CategoryTypeLockedFailure when updating category type is rejected',
    build: () {
      final categoryRepo = MockCategoryRepository();
      when(
        categoryRepo.update(
          id: foodCategory.id,
          name: foodCategory.name,
          type: CategoryType.income,
          parentId: null,
          color: null,
        ),
      ).thenReturn(TaskEither.left(const CategoryTypeLockedFailure()));
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [foodCategory],
    ),
    act: (bloc) => bloc.add(
      WorkspaceSettingsEvent.categoryUpdated(id: foodCategory.id, name: foodCategory.name, type: CategoryType.income),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.updateCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
      ),
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.updateCategory,
        error: const AppError(FailureType.custom, code: CategoryTypeLockedFailure.failureCode),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'deletes an unused category and removes it from state',
    build: () {
      final categoryRepo = MockCategoryRepository();
      when(categoryRepo.delete('cat-unused')).thenReturn(TaskEither.right(unit));
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [
        foodCategory,
        foodCategory.copyWith(id: 'cat-unused', name: 'Tạm', isSystem: false, transactionCount: 0),
      ],
    ),
    act: (bloc) => bloc.add(const WorkspaceSettingsEvent.categoryDeleted('cat-unused')),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.deleteCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [
          foodCategory,
          foodCategory.copyWith(id: 'cat-unused', name: 'Tạm', isSystem: false, transactionCount: 0),
        ],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.deleteCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'deletes an unused default (isSystem) category and removes it from state',
    build: () {
      final categoryRepo = MockCategoryRepository();
      when(categoryRepo.delete('cat-system-unused')).thenReturn(TaskEither.right(unit));
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [
        foodCategory,
        foodCategory.copyWith(id: 'cat-system-unused', name: 'Giải trí', isSystem: true, transactionCount: 0),
      ],
    ),
    act: (bloc) => bloc.add(const WorkspaceSettingsEvent.categoryDeleted('cat-system-unused')),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.deleteCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [
          foodCategory,
          foodCategory.copyWith(id: 'cat-system-unused', name: 'Giải trí', isSystem: true, transactionCount: 0),
        ],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.deleteCategory,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'rejects deleting a category with subcategories without calling repository',
    build: () {
      final categoryRepo = MockCategoryRepository();
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [salaryCategory, bonusSubcategory],
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.categoryDeleted(salaryCategory.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.deleteCategory,
        error: const AppError(FailureType.custom, code: CategoryHasChildrenFailure.failureCode),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [salaryCategory, bonusSubcategory],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'rejects deleting a category with transactions without calling repository',
    build: () {
      final categoryRepo = MockCategoryRepository();
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, MockWalletRepository());
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      categories: [foodCategory],
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.categoryDeleted(foodCategory.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.deleteCategory,
        error: const AppError(FailureType.custom, code: CategoryInUseFailure.failureCode),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        categories: [foodCategory],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'switches active ledger and loads its categories without reloading wallets on ledgerSelected',
    build: () {
      final categoryRepo = MockCategoryRepository();
      final walletRepo = MockWalletRepository();
      when(categoryRepo.getByLedgerId(workLedger.id)).thenReturn(TaskEither.right([salaryCategory]));
      return WorkspaceSettingsBloc(MockLedgerRepository(), categoryRepo, walletRepo);
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger, workLedger],
      selectedLedgerId: personalLedger.id,
      categories: [foodCategory],
      wallets: [cashWallet],
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.ledgerSelected(workLedger.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.selectLedger,
        ledgers: [personalLedger, workLedger],
        selectedLedgerId: workLedger.id,
        categories: [foodCategory],
        wallets: [cashWallet],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.selectLedger,
        ledgers: [personalLedger, workLedger],
        selectedLedgerId: workLedger.id,
        categories: [salaryCategory],
        wallets: [cashWallet],
      ),
    ],
  );

  final createdBankWallet = Wallet(
    id: 'wallet-2',
    ownerId: 'uid-123',
    name: 'Vietcombank',
    type: WalletType.bank,
    currencyCode: 'VND',
    openingBalanceMinor: 5000000,
    currentBalanceMinor: 5000000,
    sortOrder: 2,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    icon: 'landmark',
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'creates a user-owned wallet and appends it to state',
    build: () {
      final walletRepo = MockWalletRepository();
      when(
        walletRepo.create(
          name: 'Vietcombank',
          type: WalletType.bank,
          currencyCode: 'VND',
          openingBalanceMinor: 5000000,
          icon: 'landmark',
          sortOrder: 2,
        ),
      ).thenReturn(TaskEither.right(createdBankWallet));
      return WorkspaceSettingsBloc(MockLedgerRepository(), MockCategoryRepository(), walletRepo);
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      wallets: [cashWallet],
    ),
    act: (bloc) => bloc.add(
      const WorkspaceSettingsEvent.walletCreated(
        name: 'Vietcombank',
        type: WalletType.bank,
        currencyCode: 'VND',
        openingBalanceMinor: 5000000,
        icon: 'landmark',
      ),
    ),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.createWallet,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.createWallet,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet, createdBankWallet],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'updates a wallet and replaces it in state, and emits WalletCurrencyLockedFailure on currency lock error',
    build: () {
      final walletRepo = MockWalletRepository();
      when(
        walletRepo.update(
          id: cashWallet.id,
          name: 'Ví tiền mặt',
          type: WalletType.cash,
          currencyCode: 'VND',
          openingBalanceMinor: 1000000,
          icon: 'banknote',
        ),
      ).thenReturn(
        TaskEither.right(
          cashWallet.copyWith(name: 'Ví tiền mặt', openingBalanceMinor: 1000000, currentBalanceMinor: 1000000),
        ),
      );
      when(
        walletRepo.update(
          id: cashWallet.id,
          name: 'Ví tiền mặt',
          type: WalletType.cash,
          currencyCode: 'USD',
          openingBalanceMinor: 1000000,
          icon: 'banknote',
        ),
      ).thenReturn(TaskEither.left(const WalletCurrencyLockedFailure()));
      return WorkspaceSettingsBloc(MockLedgerRepository(), MockCategoryRepository(), walletRepo);
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      wallets: [cashWallet],
    ),
    act: (bloc) async {
      bloc.add(
        WorkspaceSettingsEvent.walletUpdated(
          id: cashWallet.id,
          name: 'Ví tiền mặt',
          type: WalletType.cash,
          currencyCode: 'VND',
          openingBalanceMinor: 1000000,
          icon: 'banknote',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        WorkspaceSettingsEvent.walletUpdated(
          id: cashWallet.id,
          name: 'Ví tiền mặt',
          type: WalletType.cash,
          currencyCode: 'USD',
          openingBalanceMinor: 1000000,
          icon: 'banknote',
        ),
      );
    },
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.updateWallet,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.updateWallet,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet.copyWith(name: 'Ví tiền mặt', openingBalanceMinor: 1000000, currentBalanceMinor: 1000000)],
      ),
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.updateWallet,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet.copyWith(name: 'Ví tiền mặt', openingBalanceMinor: 1000000, currentBalanceMinor: 1000000)],
      ),
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.updateWallet,
        error: const AppError(FailureType.custom, code: WalletCurrencyLockedFailure.failureCode),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet.copyWith(name: 'Ví tiền mặt', openingBalanceMinor: 1000000, currentBalanceMinor: 1000000)],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'deletes an unused wallet and removes it from state',
    build: () {
      final walletRepo = MockWalletRepository();
      when(walletRepo.delete(cashWallet.id)).thenReturn(TaskEither.right(unit));
      return WorkspaceSettingsBloc(MockLedgerRepository(), MockCategoryRepository(), walletRepo);
    },
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      wallets: [cashWallet],
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.walletDeleted(cashWallet.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.deleteWallet,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet],
      ),
      WorkspaceSettingsState(
        status: AppStatus.success,
        activeOperation: WorkspaceSettingsOperation.deleteWallet,
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: const <Wallet>[],
      ),
    ],
  );

  blocTest<WorkspaceSettingsBloc, WorkspaceSettingsState>(
    'rejects deleting a wallet with transactions without calling repository',
    build: () => WorkspaceSettingsBloc(MockLedgerRepository(), MockCategoryRepository(), MockWalletRepository()),
    seed: () => WorkspaceSettingsState(
      status: AppStatus.success,
      ledgers: [personalLedger],
      selectedLedgerId: personalLedger.id,
      wallets: [cashWallet.copyWith(transactionCount: 3)],
    ),
    act: (bloc) => bloc.add(WorkspaceSettingsEvent.walletDeleted(cashWallet.id)),
    expect: () => [
      WorkspaceSettingsState(
        status: AppStatus.failure,
        activeOperation: WorkspaceSettingsOperation.deleteWallet,
        error: const AppError(FailureType.custom, code: WalletInUseFailure.failureCode),
        ledgers: [personalLedger],
        selectedLedgerId: personalLedger.id,
        wallets: [cashWallet.copyWith(transactionCount: 3)],
      ),
    ],
  );
}
