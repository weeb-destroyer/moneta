part of 'settings_bloc.dart';

/// Device preference commands.
@freezed
class SettingsEvent with _$SettingsEvent {
  /// Restores the saved preference.
  const factory SettingsEvent.loaded() = _Loaded;

  /// Saves and applies the chosen preference.
  const factory SettingsEvent.languageChanged(Language language) = _LanguageChanged;

  /// Saves and applies appearance.
  const factory SettingsEvent.appearanceChanged(AppAppearance appearance) = _AppearanceChanged;
}
