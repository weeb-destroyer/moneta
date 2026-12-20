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
}
