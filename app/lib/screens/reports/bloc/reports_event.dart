part of 'reports_bloc.dart';

/// Events handled by [ReportsBloc].
@freezed
abstract class ReportsEvent with _$ReportsEvent {
  /// Loads wallets and accrual-basis transactions for the initial calendar month.
  const factory ReportsEvent.started() = _ReportsStarted;

  /// Reloads wallets and transactions for the currently selected month.
  const factory ReportsEvent.refreshed() = _ReportsRefreshed;

  /// Retries loading report data after a failure.
  const factory ReportsEvent.retryRequested() = _ReportsRetryRequested;

  /// Switches the reported period to [month] and reloads balances.
  const factory ReportsEvent.monthChanged(LedgerMonth month) = _ReportsMonthChanged;

  /// Toggles whether the wallet identified by [walletId] is counted in total assets for this report.
  const factory ReportsEvent.walletInclusionToggled(String walletId) = _ReportsWalletInclusionToggled;

  /// Resets all report-local wallet inclusion overrides back to each wallet's persisted `includeInTotal` setting.
  const factory ReportsEvent.walletInclusionReset() = _ReportsWalletInclusionReset;
}
