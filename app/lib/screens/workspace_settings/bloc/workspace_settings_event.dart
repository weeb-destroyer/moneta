part of 'workspace_settings_bloc.dart';

/// Events handled by [WorkspaceSettingsBloc].
@freezed
abstract class WorkspaceSettingsEvent with _$WorkspaceSettingsEvent {
  /// Loads ledgers, categories, and wallets for the signed-in user.
  const factory WorkspaceSettingsEvent.started() = _WorkspaceSettingsStarted;

  /// Retries loading workspace settings after a previous failure.
  const factory WorkspaceSettingsEvent.retryRequested() = _WorkspaceSettingsRetryRequested;

  /// Changes the active filter applied to the categories list.
  const factory WorkspaceSettingsEvent.categoryFilterChanged(CategoryFilter filter) =
      _WorkspaceSettingsCategoryFilterChanged;

  /// Creates a new ledger with [name] and [baseCurrencyCode].
  const factory WorkspaceSettingsEvent.ledgerCreated({required String name, required String baseCurrencyCode}) =
      _WorkspaceSettingsLedgerCreated;

  /// Updates an existing ledger identified by [id].
  const factory WorkspaceSettingsEvent.ledgerUpdated({
    required String id,
    required String name,
    required String baseCurrencyCode,
  }) = _WorkspaceSettingsLedgerUpdated;

  /// Duplicates an existing ledger identified by [sourceLedgerId].
  const factory WorkspaceSettingsEvent.ledgerDuplicated({
    required String sourceLedgerId,
    required String name,
    required String baseCurrencyCode,
  }) = _WorkspaceSettingsLedgerDuplicated;

  /// Deletes an existing ledger identified by [id].
  const factory WorkspaceSettingsEvent.ledgerDeleted(String id) = _WorkspaceSettingsLedgerDeleted;

  /// Selects [ledgerId] as the active ledger and loads its categories and wallets.
  const factory WorkspaceSettingsEvent.ledgerSelected(String ledgerId) = _WorkspaceSettingsLedgerSelected;

  /// Creates a new category (or subcategory when [parentId] is set) in [ledgerId].
  const factory WorkspaceSettingsEvent.categoryCreated({
    required String ledgerId,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
  }) = _WorkspaceSettingsCategoryCreated;

  /// Updates an existing category identified by [id].
  const factory WorkspaceSettingsEvent.categoryUpdated({
    required String id,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
  }) = _WorkspaceSettingsCategoryUpdated;

  /// Deletes an existing unused category identified by [id].
  const factory WorkspaceSettingsEvent.categoryDeleted(String id) = _WorkspaceSettingsCategoryDeleted;

  /// Creates a new user-owned wallet.
  const factory WorkspaceSettingsEvent.walletCreated({
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    @Default(true) bool includeInTotal,
    String? icon,
    String? color,
  }) = _WorkspaceSettingsWalletCreated;

  /// Updates an existing wallet identified by [id].
  const factory WorkspaceSettingsEvent.walletUpdated({
    required String id,
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    @Default(true) bool includeInTotal,
    String? icon,
    String? color,
  }) = _WorkspaceSettingsWalletUpdated;

  /// Deletes an existing unused wallet identified by [id].
  const factory WorkspaceSettingsEvent.walletDeleted(String id) = _WorkspaceSettingsWalletDeleted;
}
