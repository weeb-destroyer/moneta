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
    final walletsFuture = _walletRepository.getByLedgerId(activeLedgerId).run();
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
      final walletsFuture = _walletRepository.getByLedgerId(created.id).run();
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
    if (state.selectedLedgerId == event.id && remainingLedgers.isNotEmpty) {
      final nextLedgerId = remainingLedgers.first.id;
      final categoriesFuture = _categoryRepository.getByLedgerId(nextLedgerId).run();
      final walletsFuture = _walletRepository.getByLedgerId(nextLedgerId).run();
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

    emit(state.copyWith(status: AppStatus.success, error: null, ledgers: remainingLedgers));
  }
}
