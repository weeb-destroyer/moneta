import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/base.dart';
import '../models/models.dart';

part 'loans_event.dart';
part 'loans_state.dart';
part 'loans_bloc.freezed.dart';

/// Loads and manages contacts, debts, and settlements for the Loans screen.
class LoansBloc extends Bloc<LoansEvent, LoansState> {
  /// Repository for managing counterparty contacts.
  final ContactRepository _contactRepository;

  /// Repository for managing debts and settlements.
  final DebtRepository _debtRepository;

  /// Repository for reading owned ledgers.
  final LedgerRepository _ledgerRepository;

  /// Repository for reading and refreshing owned wallets.
  final WalletRepository _walletRepository;

  /// Repository for reading active categories for optional interest entries.
  final CategoryRepository _categoryRepository;

  /// Creates the loans BLoC.
  LoansBloc(
    this._contactRepository,
    this._debtRepository,
    this._ledgerRepository,
    this._walletRepository,
    this._categoryRepository,
  ) : super(const LoansState()) {
    on<_LoansStarted>(_onLoadRequested);
    on<_LoansRetryRequested>(_onLoadRequested);
    on<_LoansViewModeChanged>(_onViewModeChanged);
    on<_LoansFilterChanged>(_onFilterChanged);
    on<_LoansContactFilterChanged>(_onContactFilterChanged);
    on<_LoansContactCreated>(_onContactCreated);
    on<_LoansDebtCreated>(_onDebtCreated);
    on<_LoansDebtUpdated>(_onDebtUpdated);
    on<_LoansDebtDeleted>(_onDebtDeleted);
    on<_LoansSettlementRecorded>(_onSettlementRecorded);
    on<_LoansSettlementDeleted>(_onSettlementDeleted);
  }

  /// Loads contacts, debts, ledgers, wallets, and categories in parallel.
  Future<void> _onLoadRequested(LoansEvent event, Emitter<LoansState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LoansOperation.load, error: null));

    final contactsFuture = _contactRepository.getAll().run();
    final debtsFuture = _debtRepository.getAll().run();
    final ledgersFuture = _ledgerRepository.getAll().run();
    final walletsFuture = _walletRepository.getAll().run();
    final categoriesFuture = _categoryRepository.getAll().run();

    final contactsResult = await contactsFuture;
    final debtsResult = await debtsFuture;
    final ledgersResult = await ledgersFuture;
    final walletsResult = await walletsFuture;
    final categoriesResult = await categoriesFuture;

    final firstFailure =
        contactsResult.fold((f) => f as BaseFailure, (_) => null) ??
        debtsResult.fold((f) => f as BaseFailure, (_) => null) ??
        ledgersResult.fold((f) => f as BaseFailure, (_) => null) ??
        walletsResult.fold((f) => f as BaseFailure, (_) => null) ??
        categoriesResult.fold((f) => f as BaseFailure, (_) => null);

    if (firstFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: firstFailure.toAppError()));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        contacts: contactsResult.fold((_) => const <Contact>[], (value) => value),
        debts: debtsResult.fold((_) => const <Debt>[], (value) => value),
        ledgers: ledgersResult.fold((_) => const <Ledger>[], (value) => value),
        wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
        categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
      ),
    );
  }

  /// Switches between flat debt list and contact-grouped view.
  void _onViewModeChanged(_LoansViewModeChanged event, Emitter<LoansState> emit) {
    if (state.viewMode == event.mode) return;
    emit(state.copyWith(viewMode: event.mode));
  }

  /// Updates the active direction/status filter tab.
  void _onFilterChanged(_LoansFilterChanged event, Emitter<LoansState> emit) {
    if (state.filter == event.filter) return;
    emit(state.copyWith(filter: event.filter));
  }

  /// Updates the optional contact filter.
  void _onContactFilterChanged(_LoansContactFilterChanged event, Emitter<LoansState> emit) {
    if (state.selectedContactId == event.contactId) return;
    emit(state.copyWith(selectedContactId: event.contactId));
  }

  /// Creates a contact and keeps [LoansState.contacts] sorted alphabetically.
  Future<void> _onContactCreated(_LoansContactCreated event, Emitter<LoansState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LoansOperation.createContact, error: null));

    final result = await _contactRepository.create(name: event.name, phone: event.phone, note: event.note).run();
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final created = result.fold((_) => null, (value) => value)!;
    final updatedContacts = [...state.contacts, created]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    emit(state.copyWith(status: AppStatus.success, error: null, contacts: updatedContacts));
  }

  /// Creates a debt and refreshes wallets when a cash-flow transaction was recorded.
  Future<void> _onDebtCreated(_LoansDebtCreated event, Emitter<LoansState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LoansOperation.createDebt, error: null));

    final result = await _debtRepository
        .create(
          contactId: event.contactId,
          direction: event.direction,
          title: event.title,
          currencyCode: event.currencyCode,
          principalMinor: event.principalMinor,
          issuedAt: event.issuedAt,
          dueAt: event.dueAt,
          note: event.note,
          recordTransaction: event.recordTransaction,
          ledgerId: event.ledgerId,
          walletId: event.walletId,
          baseAmountMinor: event.principalMinor,
        )
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final created = result.fold((_) => null, (value) => value)!;
    final updatedWallets = event.recordTransaction ? await _reloadWalletsOrKeepCurrent() : state.wallets;
    emit(
      state.copyWith(status: AppStatus.success, error: null, debts: [created, ...state.debts], wallets: updatedWallets),
    );
  }

  /// Updates editable metadata for an existing debt.
  Future<void> _onDebtUpdated(_LoansDebtUpdated event, Emitter<LoansState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LoansOperation.updateDebt, error: null));

    final result = await _debtRepository
        .update(id: event.id, title: event.title, dueAt: event.dueAt, note: event.note)
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final updated = result.fold((_) => null, (value) => value)!;
    final updatedDebts = [for (final debt in state.debts) debt.id == updated.id ? updated : debt];
    emit(state.copyWith(status: AppStatus.success, error: null, debts: updatedDebts));
  }

  /// Deletes a debt atomically and refreshes wallets.
  Future<void> _onDebtDeleted(_LoansDebtDeleted event, Emitter<LoansState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LoansOperation.deleteDebt, error: null));

    final result = await _debtRepository.delete(event.id).run();
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final remainingDebts = state.debts.where((debt) => debt.id != event.id).toList(growable: false);
    final updatedWallets = await _reloadWalletsOrKeepCurrent();
    emit(state.copyWith(status: AppStatus.success, error: null, debts: remainingDebts, wallets: updatedWallets));
  }

  /// Records a settlement against a debt and refreshes wallets when wallet-tracked.
  Future<void> _onSettlementRecorded(_LoansSettlementRecorded event, Emitter<LoansState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LoansOperation.recordSettlement, error: null));

    final result = await _debtRepository
        .recordSettlement(
          debtId: event.debtId,
          principalMinor: event.principalMinor,
          interestMinor: event.interestMinor,
          settledAt: event.settledAt,
          note: event.note,
          recordTransaction: event.recordTransaction,
          ledgerId: event.ledgerId,
          walletId: event.walletId,
          interestCategoryId: event.interestCategoryId,
          basePrincipalMinor: event.principalMinor,
          baseInterestMinor: event.interestMinor > 0 ? event.interestMinor : null,
        )
        .run();

    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final updatedDebt = result.fold((_) => null, (value) => value)!;
    final updatedDebts = [for (final debt in state.debts) debt.id == updatedDebt.id ? updatedDebt : debt];
    final updatedWallets = event.recordTransaction ? await _reloadWalletsOrKeepCurrent() : state.wallets;
    emit(state.copyWith(status: AppStatus.success, error: null, debts: updatedDebts, wallets: updatedWallets));
  }

  /// Deletes a settlement and reloads debts and wallets to reflect the reversed balance.
  Future<void> _onSettlementDeleted(_LoansSettlementDeleted event, Emitter<LoansState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LoansOperation.deleteSettlement, error: null));

    final result = await _debtRepository.deleteSettlement(event.settlementId).run();
    final failure = result.fold((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final debtsResult = await _debtRepository.getAll().run();
    final debtsFailure = debtsResult.fold((f) => f, (_) => null);
    if (debtsFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: debtsFailure.toAppError()));
      return;
    }

    final updatedWallets = await _reloadWalletsOrKeepCurrent();
    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        debts: debtsResult.fold((_) => state.debts, (value) => value),
        wallets: updatedWallets,
      ),
    );
  }

  /// Reloads wallets after a mutation touching wallet transactions, falling back to current state on failure.
  Future<List<Wallet>> _reloadWalletsOrKeepCurrent() async {
    final result = await _walletRepository.getAll().run();
    return result.fold((_) => state.wallets, (value) => value);
  }
}
