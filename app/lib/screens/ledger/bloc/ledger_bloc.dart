import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

import '../../../base/base.dart';
import '../models/models.dart';

part 'ledger_event.dart';
part 'ledger_state.dart';
part 'ledger_bloc.freezed.dart';

/// Default contact display name used when creating a lending debt without choosing a borrower.
const _unknownBorrowerContactName = 'Không xác định';

/// Normalized search key matching [_unknownBorrowerContactName].
const _unknownBorrowerNormalizedKey = 'khong xac dinh';

/// Manages ledger selection, monthly transaction listing, and transaction creation, editing, and deletion.
class LedgerBloc extends Bloc<LedgerEvent, LedgerState> {
  /// Repository for reading and bootstrapping user ledgers.
  final LedgerRepository _ledgerRepository;

  /// Repository for reading categories belonging to the active ledger.
  final CategoryRepository _categoryRepository;

  /// Repository for reading user-owned wallets.
  final WalletRepository _walletRepository;

  /// Repository for reading, creating, updating, and deleting transactions in the active ledger.
  final TransactionRepository _transactionRepository;

  /// Repository for reading and quickly creating contacts for split-bill expenses and lending debts.
  final ContactRepository _contactRepository;

  /// Repository for creating receivable loans directly from the "Cho vay" category flow.
  final DebtRepository _debtRepository;

  /// Creates the ledger BLoC defaulting to the current calendar month.
  LedgerBloc(
    this._ledgerRepository,
    this._categoryRepository,
    this._walletRepository,
    this._transactionRepository,
    this._contactRepository,
    this._debtRepository,
  ) : super(LedgerState(selectedMonth: LedgerMonth.current())) {
    on<_LedgerStarted>(_onStarted);
    on<_LedgerRetryRequested>(_onRetryRequested);
    on<_LedgerRefreshed>(_onRefreshed);
    on<_LedgerSelected>(_onLedgerSelected);
    on<_LedgerMonthChanged>(_onMonthChanged);
    on<_LedgerDateBasisChanged>(_onDateBasisChanged);
    on<_LedgerSearchQueryChanged>(_onSearchQueryChanged);
    on<_LedgerWalletFilterChanged>(_onWalletFilterChanged);
    on<_LedgerCategoryFilterChanged>(_onCategoryFilterChanged);
    on<_LedgerFiltersCleared>(_onFiltersCleared);
    on<_LedgerTransactionCreated>(_onTransactionCreated);
    on<_LedgerTransactionUpdated>(_onTransactionUpdated);
    on<_LedgerTransactionDeleted>(_onTransactionDeleted);
    on<_LedgerTransactionMovedToTopOfDay>(_onTransactionMovedToTopOfDay);
    on<_LedgerContactCreated>(_onContactCreated);
    on<_LedgerSplitParticipantsRequested>(_onSplitParticipantsRequested);
    on<_LedgerSplitExpenseCreated>(_onSplitExpenseCreated);
    on<_LedgerSplitExpenseUpdated>(_onSplitExpenseUpdated);
    on<_LedgerSplitExpenseDeleted>(_onSplitExpenseDeleted);
    on<_LedgerLendingDebtCreated>(_onLendingDebtCreated);
    on<_LedgerRecentTransactionsRequested>(_onRecentTransactionsRequested);
    on<_LedgerOverviewLedgerSelected>(_onOverviewLedgerSelected);
  }

  /// Loads ledgers (bootstrapping a default personal ledger when empty) and the active month's data.
  Future<void> _onStarted(_LedgerStarted event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;
    final targetMonth = event.initialMonth ?? state.selectedMonth;
    await _loadWorkspace(emit: emit, operation: LedgerOperation.load, targetMonth: targetMonth);
  }

  /// Retries loading the workspace for the currently selected ledger and month.
  Future<void> _onRetryRequested(_LedgerRetryRequested event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;
    await _loadWorkspace(emit: emit, operation: LedgerOperation.load, targetMonth: state.selectedMonth);
  }

  /// Refreshes ledgers, categories, wallets, and transactions for the active ledger and month.
  Future<void> _onRefreshed(_LedgerRefreshed event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;
    await _loadWorkspace(emit: emit, operation: LedgerOperation.refresh, targetMonth: state.selectedMonth);
  }

  /// Switches the active ledger (or enables all-ledgers mode when `null`) and reloads categories, wallets, and transactions.
  Future<void> _onLedgerSelected(_LedgerSelected event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;
    final selectAll = event.ledgerId == null;
    if (selectAll && state.showAllLedgers) return;
    if (!selectAll && !state.showAllLedgers && state.selectedLedgerId == event.ledgerId) return;

    final keepCategoryFilter =
        selectAll ||
        (state.selectedCategoryId != null && state.categoryById[state.selectedCategoryId]?.ledgerId == event.ledgerId);
    final nextCategoryId = keepCategoryFilter ? state.selectedCategoryId : null;

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: LedgerOperation.selectLedger,
        showAllLedgers: selectAll,
        selectedLedgerId: selectAll ? state.selectedLedgerId : event.ledgerId,
        selectedCategoryId: nextCategoryId,
        error: null,
      ),
    );

    if (selectAll) {
      await _loadAllLedgersDetails(emit: emit, month: state.selectedMonth, ledgers: state.ledgers);
      return;
    }

    await _loadLedgerDetails(emit: emit, ledgerId: event.ledgerId!, month: state.selectedMonth, ledgers: state.ledgers);
  }

  /// Changes the displayed calendar month and fetches transactions for that month.
  Future<void> _onMonthChanged(_LedgerMonthChanged event, Emitter<LedgerState> emit) async {
    if (state.isLoading || state.selectedMonth == event.month) return;

    final activeLedgerId = state.selectedLedgerId;
    if (!state.showAllLedgers && activeLedgerId == null) {
      emit(state.copyWith(selectedMonth: event.month));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: LedgerOperation.changeMonth,
        selectedMonth: event.month,
        error: null,
      ),
    );

    final transactionsResult = await _fetchMonthlyTransactions(
      showAllLedgers: state.showAllLedgers,
      ledgerId: activeLedgerId,
      month: event.month,
      dateBasis: state.dateBasis,
      searchQuery: state.hasSearchQuery ? state.searchQuery : null,
      walletId: state.selectedWalletId,
      categoryIds: state.activeFilterCategoryIds,
    );

    transactionsResult.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (transactions) => emit(state.copyWith(status: AppStatus.success, error: null, transactions: transactions)),
    );
  }

  /// Changes the active timestamp basis (`transactedAt` vs `incurredAt`) and reloads monthly transactions.
  Future<void> _onDateBasisChanged(_LedgerDateBasisChanged event, Emitter<LedgerState> emit) async {
    if (state.isLoading || state.dateBasis == event.dateBasis) return;

    final activeLedgerId = state.selectedLedgerId;
    if (!state.showAllLedgers && activeLedgerId == null) {
      emit(state.copyWith(dateBasis: event.dateBasis));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: LedgerOperation.changeDateBasis,
        dateBasis: event.dateBasis,
        error: null,
      ),
    );

    final transactionsResult = await _fetchMonthlyTransactions(
      showAllLedgers: state.showAllLedgers,
      ledgerId: activeLedgerId,
      month: state.selectedMonth,
      dateBasis: event.dateBasis,
      searchQuery: state.hasSearchQuery ? state.searchQuery : null,
      walletId: state.selectedWalletId,
      categoryIds: state.activeFilterCategoryIds,
    );

    transactionsResult.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (transactions) => emit(state.copyWith(status: AppStatus.success, error: null, transactions: transactions)),
    );
  }

  /// Updates the transaction content search filter and reloads transactions for the active ledger and month.
  Future<void> _onSearchQueryChanged(_LedgerSearchQueryChanged event, Emitter<LedgerState> emit) async {
    final normalizedQuery = event.query.trim();
    if (normalizedQuery == state.searchQuery) return;

    final activeLedgerId = state.selectedLedgerId;
    if (!state.showAllLedgers && activeLedgerId == null) {
      emit(state.copyWith(searchQuery: normalizedQuery));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: LedgerOperation.searchTransactions,
        searchQuery: normalizedQuery,
        error: null,
      ),
    );

    final transactionsResult = await _fetchMonthlyTransactions(
      showAllLedgers: state.showAllLedgers,
      ledgerId: activeLedgerId,
      month: state.selectedMonth,
      dateBasis: state.dateBasis,
      searchQuery: normalizedQuery.isEmpty ? null : normalizedQuery,
      walletId: state.selectedWalletId,
      categoryIds: state.activeFilterCategoryIds,
    );

    transactionsResult.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (transactions) => emit(state.copyWith(status: AppStatus.success, error: null, transactions: transactions)),
    );
  }

  /// Updates the active wallet filter and reloads monthly transactions.
  Future<void> _onWalletFilterChanged(_LedgerWalletFilterChanged event, Emitter<LedgerState> emit) async {
    if (state.isLoading || event.walletId == state.selectedWalletId) return;

    final activeLedgerId = state.selectedLedgerId;
    if (!state.showAllLedgers && activeLedgerId == null) {
      emit(state.copyWith(selectedWalletId: event.walletId));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: LedgerOperation.filterTransactions,
        selectedWalletId: event.walletId,
        error: null,
      ),
    );

    final transactionsResult = await _fetchMonthlyTransactions(
      showAllLedgers: state.showAllLedgers,
      ledgerId: activeLedgerId,
      month: state.selectedMonth,
      dateBasis: state.dateBasis,
      searchQuery: state.hasSearchQuery ? state.searchQuery : null,
      walletId: event.walletId,
      categoryIds: state.activeFilterCategoryIds,
    );

    transactionsResult.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (transactions) => emit(state.copyWith(status: AppStatus.success, error: null, transactions: transactions)),
    );
  }

  /// Updates the active category filter and reloads monthly transactions.
  Future<void> _onCategoryFilterChanged(_LedgerCategoryFilterChanged event, Emitter<LedgerState> emit) async {
    if (state.isLoading || event.categoryId == state.selectedCategoryId) return;

    final activeLedgerId = state.selectedLedgerId;
    if (!state.showAllLedgers && activeLedgerId == null) {
      emit(state.copyWith(selectedCategoryId: event.categoryId));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: LedgerOperation.filterTransactions,
        selectedCategoryId: event.categoryId,
        error: null,
      ),
    );

    final transactionsResult = await _fetchMonthlyTransactions(
      showAllLedgers: state.showAllLedgers,
      ledgerId: activeLedgerId,
      month: state.selectedMonth,
      dateBasis: state.dateBasis,
      searchQuery: state.hasSearchQuery ? state.searchQuery : null,
      walletId: state.selectedWalletId,
      categoryIds: LedgerState.resolveFilterCategoryIds(event.categoryId, state.categories),
    );

    transactionsResult.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (transactions) => emit(state.copyWith(status: AppStatus.success, error: null, transactions: transactions)),
    );
  }

  /// Clears search query, wallet filter, and category filter, then reloads monthly transactions.
  Future<void> _onFiltersCleared(_LedgerFiltersCleared event, Emitter<LedgerState> emit) async {
    if (state.isLoading || !state.hasActiveFilters) return;

    final activeLedgerId = state.selectedLedgerId;
    if (!state.showAllLedgers && activeLedgerId == null) {
      emit(state.copyWith(searchQuery: '', selectedWalletId: null, selectedCategoryId: null));
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.loading,
        activeOperation: LedgerOperation.filterTransactions,
        searchQuery: '',
        selectedWalletId: null,
        selectedCategoryId: null,
        error: null,
      ),
    );

    final transactionsResult = await _fetchMonthlyTransactions(
      showAllLedgers: state.showAllLedgers,
      ledgerId: activeLedgerId,
      month: state.selectedMonth,
      dateBasis: state.dateBasis,
    );

    transactionsResult.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (transactions) => emit(state.copyWith(status: AppStatus.success, error: null, transactions: transactions)),
    );
  }

  /// Fetches monthly transactions for either all ledgers or [ledgerId] with optional search, wallet, and category filters.
  Future<Either<TransactionFailure, List<Transaction>>> _fetchMonthlyTransactions({
    required bool showAllLedgers,
    required String? ledgerId,
    required LedgerMonth month,
    required TransactionDateBasis dateBasis,
    String? searchQuery,
    String? walletId,
    List<String>? categoryIds,
  }) {
    if (showAllLedgers) {
      return _transactionRepository
          .getAll(
            startAt: month.startAt,
            endAt: month.endAt,
            dateBasis: dateBasis,
            searchQuery: searchQuery,
            walletId: walletId,
            categoryIds: categoryIds,
          )
          .run();
    }
    return _transactionRepository
        .getByLedgerId(
          ledgerId: ledgerId!,
          startAt: month.startAt,
          endAt: month.endAt,
          dateBasis: dateBasis,
          searchQuery: searchQuery,
          walletId: walletId,
          categoryIds: categoryIds,
        )
        .run();
  }

  /// Persists a new transaction and reloads affected ledger wallets and current-month transactions.
  Future<void> _onTransactionCreated(_LedgerTransactionCreated event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.createTransaction, error: null));

    final createResult = await _transactionRepository
        .create(
          ledgerId: event.ledgerId,
          type: event.type,
          transactedAt: event.transactedAt,
          incurredAt: event.incurredAt,
          walletId: event.walletId,
          amountMinor: event.amountMinor,
          currencyCode: event.currencyCode,
          exchangeRate: event.exchangeRate,
          baseAmountMinor: event.baseAmountMinor,
          categoryId: event.categoryId,
          destinationWalletId: event.destinationWalletId,
          destinationAmountMinor: event.destinationAmountMinor,
          destinationCurrencyCode: event.destinationCurrencyCode,
          description: event.description,
          note: event.note,
          contactIds: event.contactIds,
          reminderAt: event.reminderAt,
          reminderTitle: event.reminderTitle,
        )
        .run();

    final createFailure = createResult.fold((failure) => failure, (_) => null);
    if (createFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: createFailure.toAppError()));
      return;
    }

    final created = createResult.fold((_) => null, (value) => value)!;
    final createdTimestamp = _activeTimestamp(created);
    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: created.ledgerId,
      fallbackTransactions: state.selectedMonth.contains(createdTimestamp)
          ? [created, ...state.transactions]
          : state.transactions,
      lastCategoryIds: _updatedLastCategoryIds(
        ledgerId: created.ledgerId,
        type: created.type,
        categoryId: created.categoryId,
      ),
      lastTransactedAt: created.transactedAt,
      lastWalletId: created.walletId,
    );
  }

  /// Persists changes to an existing transaction and reloads affected wallets and current-month transactions.
  Future<void> _onTransactionUpdated(_LedgerTransactionUpdated event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.updateTransaction, error: null));

    final updateResult = await _transactionRepository
        .update(
          id: event.id,
          type: event.type,
          transactedAt: event.transactedAt,
          incurredAt: event.incurredAt,
          walletId: event.walletId,
          amountMinor: event.amountMinor,
          currencyCode: event.currencyCode,
          exchangeRate: event.exchangeRate,
          baseAmountMinor: event.baseAmountMinor,
          categoryId: event.categoryId,
          destinationWalletId: event.destinationWalletId,
          destinationAmountMinor: event.destinationAmountMinor,
          destinationCurrencyCode: event.destinationCurrencyCode,
          description: event.description,
          note: event.note,
          contactIds: event.contactIds,
          reminderAt: event.reminderAt,
          reminderTitle: event.reminderTitle,
        )
        .run();

    final updateFailure = updateResult.fold((failure) => failure, (_) => null);
    if (updateFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: updateFailure.toAppError()));
      return;
    }

    final updated = updateResult.fold((_) => null, (value) => value)!;
    final inCurrentMonth = state.selectedMonth.contains(_activeTimestamp(updated));
    final fallbackTransactions = inCurrentMonth
        ? [
            for (final tx in state.transactions)
              if (tx.id == updated.id) updated else tx,
          ]
        : state.transactions.where((tx) => tx.id != updated.id).toList(growable: false);

    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: updated.ledgerId,
      fallbackTransactions: fallbackTransactions,
    );
  }

  /// Permanently deletes a transaction and reloads affected wallets and current-month transactions.
  Future<void> _onTransactionDeleted(_LedgerTransactionDeleted event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.deleteTransaction, error: null));

    final deleteResult = await _transactionRepository.delete(event.id).run();
    final deleteFailure = deleteResult.fold((failure) => failure, (_) => null);
    if (deleteFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: deleteFailure.toAppError()));
      return;
    }

    final fallbackTransactions = state.transactions.where((tx) => tx.id != event.id).toList(growable: false);
    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: state.selectedLedgerId,
      fallbackTransactions: fallbackTransactions,
    );
  }

  /// Moves a transaction to the top of its local calendar day by setting its active timestamp
  /// to 1 second past the latest other transaction on that day.
  Future<void> _onTransactionMovedToTopOfDay(_LedgerTransactionMovedToTopOfDay event, Emitter<LedgerState> emit) async {
    final tx = event.transaction;
    if (state.isLoading || tx.type.isDebtCashFlow) return;

    final nextTimestamp = LedgerDayGroup.resolveMoveToTopTimestamp(
      transaction: tx,
      existingTransactions: state.transactions,
      dateBasis: state.dateBasis,
    );
    if (nextTimestamp == null) return;

    final syncBoth = tx.type == TransactionType.transfer || tx.transactedAt == tx.incurredAt;
    final nextTransactedAt = (syncBoth || state.dateBasis == TransactionDateBasis.transactedAt)
        ? nextTimestamp
        : tx.transactedAt;
    final nextIncurredAt = (syncBoth || state.dateBasis == TransactionDateBasis.incurredAt)
        ? nextTimestamp
        : tx.incurredAt;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.updateTransaction, error: null));

    final updateResult = await _transactionRepository
        .update(
          id: tx.id,
          type: tx.type,
          transactedAt: nextTransactedAt,
          incurredAt: nextIncurredAt,
          walletId: tx.walletId,
          amountMinor: tx.amountMinor,
          currencyCode: tx.currencyCode,
          exchangeRate: tx.exchangeRate,
          baseAmountMinor: tx.baseAmountMinor,
          categoryId: tx.categoryId,
          destinationWalletId: tx.destinationWalletId,
          destinationAmountMinor: tx.destinationAmountMinor,
          destinationCurrencyCode: tx.destinationCurrencyCode,
          description: tx.description,
          note: tx.note,
          contactIds: tx.contactIds,
          reminderAt: tx.reminderAt,
          reminderTitle: tx.reminderTitle,
        )
        .run();

    final updateFailure = updateResult.fold((failure) => failure, (_) => null);
    if (updateFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: updateFailure.toAppError()));
      return;
    }

    final updated = updateResult.fold((_) => null, (value) => value)!;
    final inCurrentMonth = state.selectedMonth.contains(_activeTimestamp(updated));
    final fallbackTransactions = inCurrentMonth
        ? [
            for (final item in state.transactions)
              if (item.id == updated.id) updated else item,
          ]
        : state.transactions.where((item) => item.id != updated.id).toList(growable: false);

    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: updated.ledgerId,
      fallbackTransactions: fallbackTransactions,
    );
  }

  /// Creates a new counterparty contact inline and inserts it into [LedgerState.contacts] sorted by name.
  Future<void> _onContactCreated(_LedgerContactCreated event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.createContact, error: null));

    final result = await _contactRepository.create(name: event.name).run();
    result.fold((failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())), (created) {
      final updatedContacts = [...state.contacts, created]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      emit(state.copyWith(status: AppStatus.success, error: null, contacts: updatedContacts));
    });
  }

  /// Loads split-bill participants for `event.transactionId` without disturbing the main ledger list view.
  Future<void> _onSplitParticipantsRequested(_LedgerSplitParticipantsRequested event, Emitter<LedgerState> emit) async {
    emit(
      state.copyWith(
        activeSplitTransactionId: event.transactionId,
        activeSplitParticipants: const <SplitExpenseParticipant>[],
        isLoadingSplitParticipants: true,
        error: null,
      ),
    );

    final result = await _transactionRepository.getSplitParticipants(event.transactionId).run();
    if (state.activeSplitTransactionId != event.transactionId) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AppStatus.failure,
          activeOperation: LedgerOperation.loadSplitParticipants,
          error: failure.toAppError(),
          isLoadingSplitParticipants: false,
        ),
      ),
      (participants) =>
          emit(state.copyWith(error: null, activeSplitParticipants: participants, isLoadingSplitParticipants: false)),
    );
  }

  /// Atomically creates a split-bill expense and reloads affected wallets and current-month transactions.
  Future<void> _onSplitExpenseCreated(_LedgerSplitExpenseCreated event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.createSplitExpense, error: null));

    final result = await _transactionRepository
        .createSplitExpense(
          ledgerId: event.ledgerId,
          transactedAt: event.transactedAt,
          incurredAt: event.incurredAt,
          walletId: event.walletId,
          categoryId: event.categoryId,
          myAmountMinor: event.myAmountMinor,
          currencyCode: event.currencyCode,
          exchangeRate: event.exchangeRate,
          baseMyAmountMinor: event.baseMyAmountMinor,
          title: event.title,
          splits: event.splits,
          description: event.description,
          note: event.note,
          contactIds: event.contactIds,
          reminderAt: event.reminderAt,
          reminderTitle: event.reminderTitle,
        )
        .run();

    final failure = result.fold((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final created = result.fold((_) => null, (value) => value)!;
    final createdTimestamp = _activeTimestamp(created);
    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: created.ledgerId,
      fallbackTransactions: state.selectedMonth.contains(createdTimestamp)
          ? [created, ...state.transactions]
          : state.transactions,
      lastCategoryIds: _updatedLastCategoryIds(
        ledgerId: created.ledgerId,
        type: created.type,
        categoryId: created.categoryId,
      ),
      lastTransactedAt: created.transactedAt,
      lastWalletId: created.walletId,
    );
  }

  /// Atomically updates a split-bill expense (or converts to/from a regular expense) and reloads state.
  Future<void> _onSplitExpenseUpdated(_LedgerSplitExpenseUpdated event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.updateSplitExpense, error: null));

    final result = await _transactionRepository
        .updateSplitExpense(
          id: event.id,
          transactedAt: event.transactedAt,
          incurredAt: event.incurredAt,
          walletId: event.walletId,
          categoryId: event.categoryId,
          myAmountMinor: event.myAmountMinor,
          currencyCode: event.currencyCode,
          exchangeRate: event.exchangeRate,
          baseMyAmountMinor: event.baseMyAmountMinor,
          title: event.title,
          splits: event.splits,
          description: event.description,
          note: event.note,
          contactIds: event.contactIds,
          reminderAt: event.reminderAt,
          reminderTitle: event.reminderTitle,
        )
        .run();

    final failure = result.fold((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final updated = result.fold((_) => null, (value) => value)!;
    final inCurrentMonth = state.selectedMonth.contains(_activeTimestamp(updated));
    final fallbackTransactions = inCurrentMonth
        ? [
            for (final tx in state.transactions)
              if (tx.id == updated.id) updated else tx,
          ]
        : state.transactions.where((tx) => tx.id != updated.id).toList(growable: false);

    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: updated.ledgerId,
      fallbackTransactions: fallbackTransactions,
    );
  }

  /// Atomically deletes a split-bill expense and all linked debt entries, then reloads state.
  Future<void> _onSplitExpenseDeleted(_LedgerSplitExpenseDeleted event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.deleteSplitExpense, error: null));

    final result = await _transactionRepository.deleteSplitExpense(event.transactionId).run();
    final failure = result.fold((value) => value, (_) => null);
    if (failure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
      return;
    }

    final fallbackTransactions = state.transactions.where((tx) => tx.id != event.transactionId).toList(growable: false);
    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: state.selectedLedgerId,
      fallbackTransactions: fallbackTransactions,
    );
  }

  /// Updates the independent ledger filter used by Overview income/expense reports.
  void _onOverviewLedgerSelected(_LedgerOverviewLedgerSelected event, Emitter<LedgerState> emit) {
    if (state.overviewLedgerId == event.ledgerId) return;
    emit(state.copyWith(overviewLedgerId: event.ledgerId));
  }

  /// Loads transactions for the last 6 calendar months across all ledgers for Overview reports.
  Future<void> _onRecentTransactionsRequested(
    _LedgerRecentTransactionsRequested event,
    Emitter<LedgerState> emit,
  ) async {
    if (state.ledgers.isEmpty) return;

    final endMonth = LedgerMonth.current();
    var startMonth = endMonth;
    for (var i = 0; i < 5; i++) {
      startMonth = startMonth.previous;
    }

    emit(state.copyWith(isLoadingRecentTransactions: true));

    final transactionsFuture = _transactionRepository
        .getAll(startAt: startMonth.startAt, endAt: endMonth.endAt, dateBasis: state.dateBasis)
        .run();
    final categoriesFuture = state.allCategories.isEmpty ? _categoryRepository.getAll().run() : null;

    final result = await transactionsFuture;
    final categoriesResult = categoriesFuture == null ? null : await categoriesFuture;
    final nextAllCategories = categoriesResult?.fold((_) => state.allCategories, (value) => value);

    result.fold(
      (_) => emit(
        state.copyWith(isLoadingRecentTransactions: false, allCategories: nextAllCategories ?? state.allCategories),
      ),
      (transactions) => emit(
        state.copyWith(
          recentTransactions: transactions,
          isLoadingRecentTransactions: false,
          allCategories: nextAllCategories ?? state.allCategories,
        ),
      ),
    );
  }

  /// Resolves the timestamp on [tx] matching the currently selected [LedgerState.dateBasis].
  DateTime _activeTimestamp(Transaction tx) => switch (state.dateBasis) {
    TransactionDateBasis.transactedAt => tx.transactedAt,
    TransactionDateBasis.incurredAt => tx.incurredAt,
  };

  /// Returns an updated [LedgerState.lastCategoryIds] map recording [categoryId] for [ledgerId] and [type].
  Map<String, String> _updatedLastCategoryIds({
    required String ledgerId,
    required TransactionType type,
    required String? categoryId,
  }) {
    if (categoryId == null || categoryId.isEmpty || type == TransactionType.transfer) {
      return state.lastCategoryIds;
    }
    return {...state.lastCategoryIds, LedgerState.lastCategoryKey(ledgerId: ledgerId, type: type): categoryId};
  }

  /// Creates a receivable loan and its linked `lend` transaction, falling back to `"Không xác định"` when no borrower is selected.
  Future<void> _onLendingDebtCreated(_LedgerLendingDebtCreated event, Emitter<LedgerState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, activeOperation: LedgerOperation.createLendingDebt, error: null));

    var updatedContacts = state.contacts;
    var resolvedContactId = event.contactId?.trim();
    if (resolvedContactId == null || resolvedContactId.isEmpty) {
      final existingUnknown = updatedContacts.firstWhereOrNull(
        (contact) => !contact.isArchived && contact.name.normalizeForSearch() == _unknownBorrowerNormalizedKey,
      );
      if (existingUnknown != null) {
        resolvedContactId = existingUnknown.id;
      } else {
        final createContactResult = await _contactRepository.create(name: _unknownBorrowerContactName).run();
        final contactFailure = createContactResult.fold((failure) => failure, (_) => null);
        if (contactFailure != null) {
          emit(state.copyWith(status: AppStatus.failure, error: contactFailure.toAppError()));
          return;
        }
        final createdContact = createContactResult.fold((_) => null, (value) => value)!;
        updatedContacts = [...updatedContacts, createdContact]
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        resolvedContactId = createdContact.id;
      }
    }

    final debtResult = await _debtRepository
        .create(
          contactId: resolvedContactId,
          direction: DebtDirection.receivable,
          title: event.title,
          currencyCode: event.currencyCode,
          principalMinor: event.amountMinor,
          issuedAt: event.transactedAt,
          recordTransaction: true,
          ledgerId: event.ledgerId,
          walletId: event.walletId,
          exchangeRate: event.exchangeRate,
          baseAmountMinor: event.baseAmountMinor,
          note: event.note,
        )
        .run();

    final debtFailure = debtResult.fold((failure) => failure, (_) => null);
    if (debtFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: debtFailure.toAppError(), contacts: updatedContacts));
      return;
    }

    await _reloadAfterTransactionMutation(
      emit: emit,
      affectedLedgerId: event.ledgerId,
      fallbackTransactions: state.transactions,
      contacts: updatedContacts,
      lastTransactedAt: event.transactedAt,
      lastWalletId: event.walletId,
    );
  }

  /// Reloads wallets and (when relevant to the active view) current-month transactions after a mutation.
  Future<void> _reloadAfterTransactionMutation({
    required Emitter<LedgerState> emit,
    required String? affectedLedgerId,
    required List<Transaction> fallbackTransactions,
    List<Contact>? contacts,
    Map<String, String>? lastCategoryIds,
    DateTime? lastTransactedAt,
    String? lastWalletId,
  }) async {
    final nextContacts = contacts ?? state.contacts;
    final nextLastCategoryIds = lastCategoryIds ?? state.lastCategoryIds;
    final nextLastTransactedAt = lastTransactedAt ?? state.lastTransactedAt;
    final nextLastWalletId = lastWalletId ?? state.lastWalletId;

    if (state.showAllLedgers) {
      final walletsFuture = _walletRepository.getAll().run();
      final transactionsFuture = _fetchMonthlyTransactions(
        showAllLedgers: true,
        ledgerId: null,
        month: state.selectedMonth,
        dateBasis: state.dateBasis,
        searchQuery: state.hasSearchQuery ? state.searchQuery : null,
        walletId: state.selectedWalletId,
        categoryIds: state.activeFilterCategoryIds,
      );
      final walletsResult = await walletsFuture;
      final transactionsResult = await transactionsFuture;

      emit(
        state.copyWith(
          status: AppStatus.success,
          error: null,
          contacts: nextContacts,
          wallets: walletsResult.fold((_) => state.wallets, (value) => value),
          transactions: transactionsResult.fold((_) => fallbackTransactions, (value) => value),
          lastCategoryIds: nextLastCategoryIds,
          lastTransactedAt: nextLastTransactedAt,
          lastWalletId: nextLastWalletId,
        ),
      );
      return;
    }

    final activeLedgerId = state.selectedLedgerId;
    if (activeLedgerId != null && (affectedLedgerId == null || affectedLedgerId == activeLedgerId)) {
      final walletsFuture = _walletRepository.getAll().run();
      final transactionsFuture = _fetchMonthlyTransactions(
        showAllLedgers: false,
        ledgerId: activeLedgerId,
        month: state.selectedMonth,
        dateBasis: state.dateBasis,
        searchQuery: state.hasSearchQuery ? state.searchQuery : null,
        walletId: state.selectedWalletId,
        categoryIds: state.activeFilterCategoryIds,
      );
      final walletsResult = await walletsFuture;
      final transactionsResult = await transactionsFuture;

      emit(
        state.copyWith(
          status: AppStatus.success,
          error: null,
          contacts: nextContacts,
          wallets: walletsResult.fold((_) => state.wallets, (value) => value),
          transactions: transactionsResult.fold((_) => fallbackTransactions, (value) => value),
          lastCategoryIds: nextLastCategoryIds,
          lastTransactedAt: nextLastTransactedAt,
          lastWalletId: nextLastWalletId,
        ),
      );
      return;
    }

    final walletsResult = await _walletRepository.getAll().run();
    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        contacts: nextContacts,
        wallets: walletsResult.fold((_) => state.wallets, (value) => value),
        lastCategoryIds: nextLastCategoryIds,
        lastTransactedAt: nextLastTransactedAt,
        lastWalletId: nextLastWalletId,
      ),
    );
  }

  /// Loads ledgers (with personal-ledger bootstrap fallback) and then loads details for the active ledger.
  Future<void> _loadWorkspace({
    required Emitter<LedgerState> emit,
    required LedgerOperation operation,
    required LedgerMonth targetMonth,
  }) async {
    emit(
      state.copyWith(status: AppStatus.loading, activeOperation: operation, selectedMonth: targetMonth, error: null),
    );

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
          transactions: const <Transaction>[],
        ),
      );
      return;
    }

    final existingSelection = state.selectedLedgerId;
    final hasExistingSelection = existingSelection != null && ledgers.any((ledger) => ledger.id == existingSelection);
    final activeLedgerId = hasExistingSelection ? existingSelection : ledgers.first.id;

    if (state.showAllLedgers) {
      await _loadAllLedgersDetails(emit: emit, month: targetMonth, ledgers: ledgers);
      return;
    }

    await _loadLedgerDetails(emit: emit, ledgerId: activeLedgerId, month: targetMonth, ledgers: ledgers);
  }

  /// Loads categories, wallets, contacts, and monthly transactions across all user ledgers in parallel.
  Future<void> _loadAllLedgersDetails({
    required Emitter<LedgerState> emit,
    required LedgerMonth month,
    required List<Ledger> ledgers,
  }) async {
    final categoriesFuture = _categoryRepository.getAll().run();
    final walletsFuture = _walletRepository.getAll().run();
    final contactsFuture = _contactRepository.getAll().run();
    final transactionsFuture = _fetchMonthlyTransactions(
      showAllLedgers: true,
      ledgerId: null,
      month: month,
      dateBasis: state.dateBasis,
      searchQuery: state.hasSearchQuery ? state.searchQuery : null,
      walletId: state.selectedWalletId,
      categoryIds: state.activeFilterCategoryIds,
    );

    final categoriesResult = await categoriesFuture;
    final walletsResult = await walletsFuture;
    final contactsResult = await contactsFuture;
    final transactionsResult = await transactionsFuture;

    final categoriesFailure = categoriesResult.fold((failure) => failure, (_) => null);
    if (categoriesFailure != null) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          error: categoriesFailure.toAppError(),
          ledgers: ledgers,
          showAllLedgers: true,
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
          showAllLedgers: true,
        ),
      );
      return;
    }

    final transactionsFailure = transactionsResult.fold((failure) => failure, (_) => null);
    if (transactionsFailure != null) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          error: transactionsFailure.toAppError(),
          ledgers: ledgers,
          showAllLedgers: true,
          categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
          wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
          contacts: contactsResult.fold((_) => state.contacts, (value) => value),
        ),
      );
      return;
    }

    final loadedCategories = categoriesResult.fold((_) => const <Category>[], (value) => value);
    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        ledgers: ledgers,
        showAllLedgers: true,
        categories: loadedCategories,
        allCategories: loadedCategories,
        wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
        contacts: contactsResult.fold((_) => state.contacts, (value) => value),
        transactions: transactionsResult.fold((_) => const <Transaction>[], (value) => value),
      ),
    );
  }

  /// Loads categories, wallets, contacts, and monthly transactions for [ledgerId] in parallel.
  Future<void> _loadLedgerDetails({
    required Emitter<LedgerState> emit,
    required String ledgerId,
    required LedgerMonth month,
    required List<Ledger> ledgers,
  }) async {
    final categoriesFuture = _categoryRepository.getByLedgerId(ledgerId).run();
    final walletsFuture = _walletRepository.getAll().run();
    final contactsFuture = _contactRepository.getAll().run();
    final transactionsFuture = _fetchMonthlyTransactions(
      showAllLedgers: false,
      ledgerId: ledgerId,
      month: month,
      dateBasis: state.dateBasis,
      searchQuery: state.hasSearchQuery ? state.searchQuery : null,
      walletId: state.selectedWalletId,
      categoryIds: state.activeFilterCategoryIds,
    );

    final categoriesResult = await categoriesFuture;
    final walletsResult = await walletsFuture;
    final contactsResult = await contactsFuture;
    final transactionsResult = await transactionsFuture;

    final categoriesFailure = categoriesResult.fold((failure) => failure, (_) => null);
    if (categoriesFailure != null) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          error: categoriesFailure.toAppError(),
          ledgers: ledgers,
          selectedLedgerId: ledgerId,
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
          selectedLedgerId: ledgerId,
        ),
      );
      return;
    }

    final transactionsFailure = transactionsResult.fold((failure) => failure, (_) => null);
    if (transactionsFailure != null) {
      emit(
        state.copyWith(
          status: AppStatus.failure,
          error: transactionsFailure.toAppError(),
          ledgers: ledgers,
          selectedLedgerId: ledgerId,
          categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
          wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
          contacts: contactsResult.fold((_) => state.contacts, (value) => value),
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        ledgers: ledgers,
        selectedLedgerId: ledgerId,
        categories: categoriesResult.fold((_) => const <Category>[], (value) => value),
        wallets: walletsResult.fold((_) => const <Wallet>[], (value) => value),
        contacts: contactsResult.fold((_) => state.contacts, (value) => value),
        transactions: transactionsResult.fold((_) => const <Transaction>[], (value) => value),
      ),
    );
  }
}
