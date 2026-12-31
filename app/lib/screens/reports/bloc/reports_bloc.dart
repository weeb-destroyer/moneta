import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base.dart';
import '../../ledger/models/models.dart';
import '../models/models.dart';

part 'reports_event.dart';
part 'reports_state.dart';
part 'reports_bloc.freezed.dart';

/// Far-future upper bound used to fetch all accrual-basis transactions from the period start onward.
final DateTime _farFutureEndAt = DateTime.utc(9999, 12, 31);

/// Loads wallets and accrual-basis transactions to compute per-wallet period balances and total assets.
@injectable
class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  /// Repository for reading active user wallets.
  final WalletRepository _walletRepository;

  /// Repository for reading accrual-basis transactions across all ledgers.
  final TransactionRepository _transactionRepository;

  /// Creates the reports BLoC initialized to the current calendar month.
  ReportsBloc(this._walletRepository, this._transactionRepository)
    : super(ReportsState(selectedMonth: LedgerMonth.current())) {
    on<_ReportsStarted>(_onStarted);
    on<_ReportsRefreshed>(_onRefreshed);
    on<_ReportsRetryRequested>(_onRetryRequested);
    on<_ReportsMonthChanged>(_onMonthChanged);
    on<_ReportsWalletInclusionToggled>(_onWalletInclusionToggled);
    on<_ReportsWalletInclusionReset>(_onWalletInclusionReset);
  }

  /// Loads wallets and transactions on initial entry.
  Future<void> _onStarted(_ReportsStarted event, Emitter<ReportsState> emit) async {
    if (state.isLoading) return;
    await _loadReport(emit, month: state.selectedMonth, operation: ReportsOperation.load);
  }

  /// Reloads wallets and transactions for the active calendar month.
  Future<void> _onRefreshed(_ReportsRefreshed event, Emitter<ReportsState> emit) async {
    if (state.isLoading) return;
    await _loadReport(emit, month: state.selectedMonth, operation: ReportsOperation.refresh);
  }

  /// Retries loading report data after a failure.
  Future<void> _onRetryRequested(_ReportsRetryRequested event, Emitter<ReportsState> emit) async {
    if (state.isLoading) return;
    await _loadReport(emit, month: state.selectedMonth, operation: ReportsOperation.load);
  }

  /// Switches the active calendar month and reloads period balances.
  Future<void> _onMonthChanged(_ReportsMonthChanged event, Emitter<ReportsState> emit) async {
    if (state.isLoading || event.month == state.selectedMonth) return;
    await _loadReport(emit, month: event.month, operation: ReportsOperation.changeMonth);
  }

  /// Toggles report-local total-asset inclusion for a single wallet.
  void _onWalletInclusionToggled(_ReportsWalletInclusionToggled event, Emitter<ReportsState> emit) {
    final wallet = state.wallets.where((item) => item.id == event.walletId).firstOrNull;
    if (wallet == null) return;

    final currentIncluded = state.walletInclusionOverrides[wallet.id] ?? wallet.includeInTotal;
    final nextIncluded = !currentIncluded;
    final nextOverrides = Map<String, bool>.from(state.walletInclusionOverrides);

    if (nextIncluded == wallet.includeInTotal) {
      nextOverrides.remove(wallet.id);
    } else {
      nextOverrides[wallet.id] = nextIncluded;
    }

    emit(state.copyWith(walletInclusionOverrides: Map.unmodifiable(nextOverrides)));
  }

  /// Clears all temporary wallet inclusion overrides so every wallet follows its persisted setting.
  void _onWalletInclusionReset(_ReportsWalletInclusionReset event, Emitter<ReportsState> emit) {
    if (!state.hasCustomWalletSelection) return;
    emit(state.copyWith(walletInclusionOverrides: const <String, bool>{}));
  }

  /// Fetches active wallets and accrual-basis transactions from `month.startAt` onward in parallel.
  Future<void> _loadReport(
    Emitter<ReportsState> emit, {
    required LedgerMonth month,
    required ReportsOperation operation,
  }) async {
    emit(state.copyWith(status: AppStatus.loading, activeOperation: operation, selectedMonth: month, error: null));

    final walletsFuture = _walletRepository.getAll().run();
    final transactionsFuture = _transactionRepository
        .getAll(startAt: month.startAt, endAt: _farFutureEndAt, dateBasis: TransactionDateBasis.incurredAt)
        .run();

    final walletsResult = await walletsFuture;
    final transactionsResult = await transactionsFuture;

    final walletsFailure = walletsResult.getLeft().toNullable();
    if (walletsFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: walletsFailure.toAppError()));
      return;
    }

    final transactionsFailure = transactionsResult.getLeft().toNullable();
    if (transactionsFailure != null) {
      emit(state.copyWith(status: AppStatus.failure, error: transactionsFailure.toAppError()));
      return;
    }

    final wallets = walletsResult.getRight().toNullable() ?? const <Wallet>[];
    final transactions = transactionsResult.getRight().toNullable() ?? const <Transaction>[];

    // Drop overrides for wallets that no longer exist or whose default now matches the override.
    final activeWalletById = {for (final wallet in wallets) wallet.id: wallet};
    final prunedOverrides = <String, bool>{
      for (final entry in state.walletInclusionOverrides.entries)
        if (activeWalletById[entry.key] != null && activeWalletById[entry.key]!.includeInTotal != entry.value)
          entry.key: entry.value,
    };

    emit(
      state.copyWith(
        status: AppStatus.success,
        error: null,
        wallets: wallets,
        transactionsFromStart: transactions,
        walletInclusionOverrides: Map.unmodifiable(prunedOverrides),
      ),
    );
  }
}
