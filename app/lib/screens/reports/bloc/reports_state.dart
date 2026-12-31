part of 'reports_bloc.dart';

/// Asynchronous operation currently executing in [ReportsBloc].
enum ReportsOperation {
  /// Initial load of wallets and transactions for the active period.
  load,

  /// Reloading wallets and transactions for the active period.
  refresh,

  /// Switching the reported period to another calendar month.
  changeMonth,
}

/// Presentation state for the financial reports screen.
@freezed
abstract class ReportsState with _$ReportsState, AppStatusMixin {
  const ReportsState._();

  /// Creates the financial reports presentation state.
  const factory ReportsState({
    /// Status of the most recent asynchronous operation.
    @Default(AppStatus.initial) AppStatus status,

    /// Presentation error emitted by the most recent failed operation.
    AppError? error,

    /// Operation associated with the current loading/error/success transition.
    ReportsOperation? activeOperation,

    /// Calendar month currently reported.
    required LedgerMonth selectedMonth,

    /// Active user-owned wallets loaded for the report.
    @Default(<Wallet>[]) List<Wallet> wallets,

    /// Accrual-basis transactions from `selectedMonth.startAt` onward used to derive opening and closing balances.
    @Default(<Transaction>[]) List<Transaction> transactionsFromStart,

    /// Temporary report-local overrides for wallet inclusion in total assets, keyed by wallet ID.
    @Default(<String, bool>{}) Map<String, bool> walletInclusionOverrides,
  }) = _ReportsState;

  /// Set of wallet IDs currently included in total assets for this report.
  Set<String> get includedWalletIds => {
    for (final wallet in wallets)
      if (walletInclusionOverrides[wallet.id] ?? wallet.includeInTotal) wallet.id,
  };

  /// Whether the user has overridden at least one wallet's default `includeInTotal` flag in this report.
  bool get hasCustomWalletSelection => walletInclusionOverrides.isNotEmpty;

  /// Opening and closing balance rows for every active wallet in [selectedMonth].
  List<WalletPeriodBalanceRow> get walletRows => WalletBalanceReport.buildRows(
    wallets: wallets,
    transactionsFromStart: transactionsFromStart,
    month: selectedMonth,
    includedWalletIds: includedWalletIds,
  );

  /// Aggregated opening and closing total assets grouped by currency for included wallets.
  List<CurrencyAssetSummary> get totalAssetsByCurrency => WalletBalanceReport.summarizeIncluded(walletRows);

  /// Number of wallets currently included in total assets.
  int get includedWalletCount => includedWalletIds.length;

  /// Number of wallets currently excluded from total assets.
  int get excludedWalletCount => wallets.length - includedWalletCount;
}
