import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/base.dart';
import '../models/models.dart';

part 'workspace_settings_event.dart';
part 'workspace_settings_state.dart';
part 'workspace_settings_bloc.freezed.dart';

/// Loads ledgers, categories, and wallets from Supabase for the workspace settings screen.
class WorkspaceSettingsBloc extends Bloc<WorkspaceSettingsEvent, WorkspaceSettingsState> {
  /// Repository for bootstrapping and reading user ledgers.
  final LedgerRepository _ledgerRepository;

  /// Repository for reading categories belonging to a ledger.
  final CategoryRepository _categoryRepository;

  /// Repository for reading wallets belonging to a ledger.
  final WalletRepository _walletRepository;

  /// Creates the workspace settings BLoC.
  WorkspaceSettingsBloc(this._ledgerRepository, this._categoryRepository, this._walletRepository)
    : super(const WorkspaceSettingsState()) {
    on<_WorkspaceSettingsStarted>(_onLoadRequested);
    on<_WorkspaceSettingsRetryRequested>(_onLoadRequested);
    on<_WorkspaceSettingsCategoryFilterChanged>(_onCategoryFilterChanged);
    on<_WorkspaceSettingsLedgerCreated>(_onLedgerCreated);
    on<_WorkspaceSettingsLedgerUpdated>(_onLedgerUpdated);
    on<_WorkspaceSettingsLedgerDuplicated>(_onLedgerDuplicated);
    on<_WorkspaceSettingsLedgerDeleted>(_onLedgerDeleted);
    on<_WorkspaceSettingsLedgerSelected>(_onLedgerSelected);
    on<_WorkspaceSettingsCategoryCreated>(_onCategoryCreated);
    on<_WorkspaceSettingsCategoryUpdated>(_onCategoryUpdated);
    on<_WorkspaceSettingsCategoryDeleted>(_onCategoryDeleted);
    on<_WorkspaceSettingsWalletCreated>(_onWalletCreated);
    on<_WorkspaceSettingsWalletUpdated>(_onWalletUpdated);
    on<_WorkspaceSettingsWalletDeleted>(_onWalletDeleted);
  }

  /// Loads ledgers (bootstrapping a default personal ledger when empty), then loads categories and wallets.
  Future<void> _onLoadRequested(WorkspaceSettingsEvent event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.load, error: null));

    final initialLedgersResult = await _ledgerRepository.getAll().run();
    final initialFailure = initialLedgersResult.fold((failure) => failure, (_) => null);
    if (initialFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: initialFailure.toAppError()));
      return;
    }

    var ledgers = initialLedgersResult.fold((_) => const <Ledger>[], (value) => value);

    if (ledgers.isEmpty) {
      final bootstrapResult = await _ledgerRepository.bootstrapPersonalLedger().run();
      final bootstrapFailure = bootstrapResult.fold((failure) => failure, (_) => null);
      if (bootstrapFailure != null) {
        emit(state.copyWith(status: AppStatus.failure, error: bootstrapFailure.toAppError()));
        return;
      }

      final refreshedLedgersResult = await _ledgerRepository.getAll().run();
      final refreshedFailure = refreshedLedgersResult.fold((failure) => failure, (_) => null);
      if (refreshedFailure != null) {
        emit(state.copyWith(status: AppStatus.failure, error: refreshedFailure.toAppError()));
        return;
      }
      ledgers = refreshedLedgersResult.fold((_) => const <Ledger>[], (value) => value);
    }

    if (ledgers.isEmpty) {
      emit(
        state.copyWith(
          status: AppStatus.success,
          error: null,
          ledgers: const <Ledger>[],
          selectedLedgerId: null,
          categories: const <Category>[],
          wallets: const <Wallet>[],
        ),
      );
      return;
    }

    final activeLedgerId = ledgers.first.id;
    final categoriesFuture = _categoryRepository.getByLedgerId(activeLedgerId).run();
    final walletsFuture = _walletRepository.getAll().run();
    final categoriesResult = await categoriesFuture;
    final walletsResult = await walletsFuture;

    final categoriesFailure = categoriesResult.fold((failure) => failure, (_) => null);
    if (categoriesFailure != null) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          error: categoriesFailure.toAppError(),
          ledgers: ledgers,
          selectedLedgerId: activeLedgerId,
        ),
      );
      return;
    }

    final walletsFailure = walletsResult.fold((failure) => failure, (_) => null);
    if (walletsFailure != null) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          error: walletsFailure.toAppError(),
          ledgers: ledgers,
          selectedLedgerId: activeLedgerId,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        ledgers: ledgers,
        selectedLedgerId: activeLedgerId,
        categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
        wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
      ),
    );
  }

  /// Updates the active category filter tab without re-fetching remote data.
  void _onCategoryFilterChanged(_WorkspaceSettingsCategoryFilterChanged event, Emitter<WorkspaceSettingsState> emit) {
    if (state.categoryFilter == event.filter) return;
    emit(state.copyWith(categoryFilter: event.filter));
  }

  /// Creates a new ledger and appends it to [WorkspaceSettingsState.ledgers].
  Future<void> _onLedgerCreated(_WorkspaceSettingsLedgerCreated event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.createLedger, error: null),
    );

    final result = await _ledgerRepository.create(name: event.name, baseCurrencyCode: event.baseCurrencyCode).run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final created = result.fold((_) => null, (value) => value)!;
    final updatedLedgers = [...state.ledgers, created];

    if (state.selectedLedgerId == null) {
      final categoriesFuture = _categoryRepository.getByLedgerId(created.id).run();
      final walletsFuture = _walletRepository.getAll().run();
      final categoriesResult = await categoriesFuture;
      final walletsResult = await walletsFuture;

      final categoriesFailure = categoriesResult.fold((f) => f, (_) => null);
      if (categoriesFailure != null) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: categoriesFailure.toAppError(),
            ledgers: updatedLedgers,
            selectedLedgerId: created.id,
          ),
        );
        return;
      }

      final walletsFailure = walletsResult.fold((f) => f, (_) => null);
      if (walletsFailure != null) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: walletsFailure.toAppError(),
            ledgers: updatedLedgers,
            selectedLedgerId: created.id,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AppStatus.success,
          error: null,
          ledgers: updatedLedgers,
          selectedLedgerId: created.id,
          categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
          wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
        ),
      );
      return;
    }

    emit(state.copyWith(status: AppStatus.success, error: null, ledgers: updatedLedgers));
  }

  /// Updates an existing ledger and replaces it in [WorkspaceSettingsState.ledgers].
  Future<void> _onLedgerUpdated(_WorkspaceSettingsLedgerUpdated event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.updateLedger, error: null),
    );

    final result = await _ledgerRepository
        .update(id: event.id, name: event.name, baseCurrencyCode: event.baseCurrencyCode)
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final updated = result.fold((_) => null, (value) => value)!;
    final updatedLedgers = [for (final ledger in state.ledgers) ledger.id == updated.id ? updated : ledger];
    emit(state.copyWith(status: AppStatus.success, error: null, ledgers: updatedLedgers));
  }

  /// Duplicates an existing ledger and appends the copy to [WorkspaceSettingsState.ledgers].
  Future<void> _onLedgerDuplicated(
    _WorkspaceSettingsLedgerDuplicated event,
    Emitter<WorkspaceSettingsState> emit,
  ) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.duplicateLedger,
        error: null,
      ),
    );

    final result = await _ledgerRepository
        .duplicate(sourceLedgerId: event.sourceLedgerId, name: event.name, baseCurrencyCode: event.baseCurrencyCode)
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final duplicated = result.fold((_) => null, (value) => value)!;
    emit(state.copyWith(status: AppStatus.success, error: null, ledgers: [...state.ledgers, duplicated]));
  }

  /// Deletes a ledger when more than one ledger exists, reloading categories/wallets if the active ledger was removed.
  Future<void> _onLedgerDeleted(_WorkspaceSettingsLedgerDeleted event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    if (!state.canDeleteLedger) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          activeOperation: WorkspaceSettingsOperation.deleteLedger,
          error: const LedgerLastRemainingFailure().toAppError(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.deleteLedger, error: null),
    );

    final result = await _ledgerRepository.delete(event.id).run();
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final remainingLedgers = state.ledgers.where((ledger) => ledger.id != event.id).toList(growable: false);
    final walletsFuture = _walletRepository.getAll().run();

    if (state.selectedLedgerId == event.id && remainingLedgers.isNotEmpty) {
      final nextLedgerId = remainingLedgers.first.id;
      final categoriesFuture = _categoryRepository.getByLedgerId(nextLedgerId).run();
      final categoriesResult = await categoriesFuture;
      final walletsResult = await walletsFuture;

      final categoriesFailure = categoriesResult.fold((f) => f, (_) => null);
      if (categoriesFailure != null) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: categoriesFailure.toAppError(),
            ledgers: remainingLedgers,
            selectedLedgerId: nextLedgerId,
          ),
        );
        return;
      }

      final walletsFailure = walletsResult.fold((f) => f, (_) => null);
      if (walletsFailure != null) {
        emit(
          state.copyWith(
            status: AppStatus.failure,
            error: walletsFailure.toAppError(),
            ledgers: remainingLedgers,
            selectedLedgerId: nextLedgerId,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AppStatus.success,
          error: null,
          ledgers: remainingLedgers,
          selectedLedgerId: nextLedgerId,
          categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
          wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
        ),
      );
      return;
    }

    final walletsResult = await walletsFuture;
    final updatedWallets = walletsResult.fold((_) => state.wallets, (value) => value);
    emit(state.copyWith(status: AppStatus.success, error: null, ledgers: remainingLedgers, wallets: updatedWallets));
  }

  /// Switches the active ledger and loads its categories.
  Future<void> _onLedgerSelected(_WorkspaceSettingsLedgerSelected event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading || state.selectedLedgerId == event.ledgerId) return;

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.selectLedger,
        selectedLedgerId: event.ledgerId,
        error: null,
      ),
    );

    final categoriesResult = await _categoryRepository.getByLedgerId(event.ledgerId).run();

    final categoriesFailure = categoriesResult.fold((f) => f, (_) => null);
    if (categoriesFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: categoriesFailure.toAppError()));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        selectedLedgerId: event.ledgerId,
        categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
      ),
    );
  }

  /// Creates a new category (or subcategory) in the requested ledger and appends it when matching the active ledger.
  Future<void> _onCategoryCreated(_WorkspaceSettingsCategoryCreated event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.createCategory,
        error: null,
      ),
    );

    final isActiveLedger = event.ledgerId == state.selectedLedgerId;
    final nextSortOrder = isActiveLedger
        ? (state.categories.isEmpty
              ? 1
              : state.categories.map((category) => category.sortOrder).reduce((a, b) => a > b ? a : b) + 1)
        : null;

    final result = await _categoryRepository
        .create(
          ledgerId: event.ledgerId,
          name: event.name,
          type: event.type,
          parentId: event.parentId,
          color: event.color,
          sortOrder: nextSortOrder,
        )
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final created = result.fold((_) => null, (value) => value)!;
    final updatedCategories = isActiveLedger ? [...state.categories, created] : state.categories;
    final updatedLedgers = _adjustLedgerCategoryCount(state.ledgers, event.ledgerId, 1);
    emit(
      state.copyWith(status: AppStatus.success, error: null, ledgers: updatedLedgers, categories: updatedCategories),
    );
  }

  /// Updates an existing category and replaces it in [WorkspaceSettingsState.categories].
  Future<void> _onCategoryUpdated(_WorkspaceSettingsCategoryUpdated event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.updateCategory,
        error: null,
      ),
    );

    final result = await _categoryRepository
        .update(id: event.id, name: event.name, type: event.type, parentId: event.parentId, color: event.color)
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final updated = result.fold((_) => null, (value) => value)!;
    final updatedCategories = [for (final category in state.categories) category.id == updated.id ? updated : category];
    emit(state.copyWith(status: AppStatus.success, error: null, categories: updatedCategories));
  }

  /// Deletes an unused category when it has no direct subcategories or recorded transactions.
  Future<void> _onCategoryDeleted(_WorkspaceSettingsCategoryDeleted event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    if (state.hasSubcategories(event.id)) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          activeOperation: WorkspaceSettingsOperation.deleteCategory,
          error: const CategoryHasChildrenFailure().toAppError(),
        ),
      );
      return;
    }

    Category? target;
    for (final category in state.categories) {
      if (category.id == event.id) {
        target = category;
        break;
      }
    }

    if (target != null && target.isSystem) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          activeOperation: WorkspaceSettingsOperation.deleteCategory,
          error: const CategorySystemProtectedFailure().toAppError(),
        ),
      );
      return;
    }

    if (target != null && target.transactionCount > 0) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          activeOperation: WorkspaceSettingsOperation.deleteCategory,
          error: const CategoryInUseFailure().toAppError(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: WorkspaceSettingsOperation.deleteCategory,
        error: null,
      ),
    );

    final result = await _categoryRepository.delete(event.id).run();
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final remainingCategories = state.categories.where((category) => category.id != event.id).toList(growable: false);
    final updatedLedgers = target == null
        ? state.ledgers
        : _adjustLedgerCategoryCount(state.ledgers, target.ledgerId, -1);
    emit(
      state.copyWith(status: AppStatus.success, error: null, ledgers: updatedLedgers, categories: remainingCategories),
    );
  }

  /// Creates a new user-owned wallet and appends it to [WorkspaceSettingsState.wallets].
  Future<void> _onWalletCreated(_WorkspaceSettingsWalletCreated event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.createWallet, error: null),
    );

    final nextSortOrder = state.wallets.isEmpty
        ? 1
        : state.wallets.map((wallet) => wallet.sortOrder).reduce((a, b) => a > b ? a : b) + 1;

    final result = await _walletRepository
        .create(
          name: event.name,
          type: event.type,
          currencyCode: event.currencyCode,
          openingBalanceMinor: event.openingBalanceMinor,
          includeInTotal: event.includeInTotal,
          icon: event.icon,
          color: event.color,
          sortOrder: nextSortOrder,
        )
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final created = result.fold((_) => null, (value) => value)!;
    emit(state.copyWith(status: AppStatus.success, error: null, wallets: [...state.wallets, created]));
  }

  /// Updates an existing wallet and replaces it in [WorkspaceSettingsState.wallets].
  Future<void> _onWalletUpdated(_WorkspaceSettingsWalletUpdated event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    emit(
      state.copyWith(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.updateWallet, error: null),
    );

    final result = await _walletRepository
        .update(
          id: event.id,
          name: event.name,
          type: event.type,
          currencyCode: event.currencyCode,
          openingBalanceMinor: event.openingBalanceMinor,
          includeInTotal: event.includeInTotal,
          icon: event.icon,
          color: event.color,
        )
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final updated = result.fold((_) => null, (value) => value)!;
    final updatedWallets = [for (final wallet in state.wallets) wallet.id == updated.id ? updated : wallet];
    emit(state.copyWith(status: AppStatus.success, error: null, wallets: updatedWallets));
  }

  /// Deletes an unused wallet when it has no recorded transactions.
  Future<void> _onWalletDeleted(_WorkspaceSettingsWalletDeleted event, Emitter<WorkspaceSettingsState> emit) async {
    if (state.isLoading) return;

    Wallet? target;
    for (final wallet in state.wallets) {
      if (wallet.id == event.id) {
        target = wallet;
        break;
      }
    }

    if (target != null && target.transactionCount > 0) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          activeOperation: WorkspaceSettingsOperation.deleteWallet,
          error: const WalletInUseFailure().toAppError(),
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: AppStatus.loading, activeOperation: WorkspaceSettingsOperation.deleteWallet, error: null),
    );

    final result = await _walletRepository.delete(event.id).run();
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final remainingWallets = state.wallets.where((wallet) => wallet.id != event.id).toList(growable: false);
    emit(state.copyWith(status: AppStatus.success, error: null, wallets: remainingWallets));
  }

  /// Returns [ledgers] with the matching ledger's `categoryCount` shifted by [delta], clamped at zero.
  List<Ledger> _adjustLedgerCategoryCount(List<Ledger> ledgers, String ledgerId, int delta) {
    return [
      for (final ledger in ledgers)
        if (ledger.id == ledgerId)
          ledger.copyWith(categoryCount: (ledger.categoryCount + delta).clamp(0, 1 << 30))
        else
          ledger,
    ];
  }
}
