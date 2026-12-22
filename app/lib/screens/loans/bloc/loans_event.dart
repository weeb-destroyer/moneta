part of 'loans_bloc.dart';

/// Events handled by [LoansBloc].
@freezed
sealed class LoansEvent with _$LoansEvent {
  /// Loads contacts, debts, ledgers, wallets, and categories when the Loans screen opens.
  const factory LoansEvent.started() = _LoansStarted;

  /// Retries loading Loans screen data after a failure.
  const factory LoansEvent.retryRequested() = _LoansRetryRequested;

  /// Switches between flat debt view and contact-grouped view.
  const factory LoansEvent.viewModeChanged(LoansViewMode mode) = _LoansViewModeChanged;

  /// Updates the active direction/status filter tab.
  const factory LoansEvent.filterChanged(LoansFilter filter) = _LoansFilterChanged;

  /// Filters visible debts to [contactId], or clears the contact filter when `null`.
  const factory LoansEvent.contactFilterChanged(String? contactId) = _LoansContactFilterChanged;

  /// Creates a new counterparty contact inline.
  const factory LoansEvent.contactCreated({required String name, String? phone, String? note}) = _LoansContactCreated;

  /// Creates a new debt and optionally records its originating cash-flow transaction.
  const factory LoansEvent.debtCreated({
    required String contactId,
    required DebtDirection direction,
    required String title,
    required String currencyCode,
    required int principalMinor,
    required DateTime issuedAt,
    DateTime? dueAt,
    String? note,
    @Default(false) bool recordTransaction,
    String? ledgerId,
    String? walletId,
  }) = _LoansDebtCreated;

  /// Updates editable metadata for an existing debt.
  const factory LoansEvent.debtUpdated({required String id, required String title, DateTime? dueAt, String? note}) =
      _LoansDebtUpdated;

  /// Deletes a debt and atomically reverses all linked transactions.
  const factory LoansEvent.debtDeleted(String id) = _LoansDebtDeleted;

  /// Records a repayment or collection against [debtId] with optional interest.
  const factory LoansEvent.settlementRecorded({
    required String debtId,
    required int principalMinor,
    @Default(0) int interestMinor,
    required DateTime settledAt,
    String? note,
    @Default(false) bool recordTransaction,
    String? ledgerId,
    String? walletId,
    String? interestCategoryId,
  }) = _LoansSettlementRecorded;

  /// Deletes a settlement and atomically reverses its balance and transaction impact.
  const factory LoansEvent.settlementDeleted({required String debtId, required String settlementId}) =
      _LoansSettlementDeleted;
}
