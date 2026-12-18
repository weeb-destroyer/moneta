part of 'settings_bloc.dart';

/// Device preferences and storage operation feedback.
@freezed
abstract class SettingsState with _$SettingsState, AppStatusMixin {
  /// Enables shared status getters.
  const SettingsState._();

  /// Creates a device-default snapshot.
  const factory SettingsState({
    /// Active language preference.
    @Default(Language.system) Language language,

    /// Active interface appearance.
    @Default(AppAppearance.system) AppAppearance appearance,

    /// Phase of the latest storage operation.
    @Default(AppStatus.initial) AppStatus status,

    /// Storage failure presented by the shared listener.
    AppError? error,
  }) = _SettingsState;
}
