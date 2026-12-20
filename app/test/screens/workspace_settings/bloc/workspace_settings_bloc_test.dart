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
      const WorkspaceSettingsState(status: AppStatus.loading),
      WorkspaceSettingsState(
        status: AppStatus.success,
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
      const WorkspaceSettingsState(status: AppStatus.loading),
      WorkspaceSettingsState(
        status: AppStatus.success,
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
      const WorkspaceSettingsState(status: AppStatus.loading),
      const WorkspaceSettingsState(status: AppStatus.failure, error: AppError(FailureType.network)),
      const WorkspaceSettingsState(status: AppStatus.loading),
      const WorkspaceSettingsState(status: AppStatus.failure, error: AppError(FailureType.network)),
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
}
