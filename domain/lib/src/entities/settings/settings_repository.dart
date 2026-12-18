part of 'settings.dart';

/// Persists device preferences independently of the signed-in account.
abstract class SettingsRepository extends BaseRepository<SettingsFailure> {
  /// Reads the preference, defaulting to the device for unknown values.
  TaskEither<SettingsFailure, Language> readLanguage();

  /// Saves the preference for subsequent launches.
  TaskEither<SettingsFailure, void> saveLanguage(Language language);

  /// Reads appearance, defaulting to the system for unknown values.
  TaskEither<SettingsFailure, AppAppearance> readAppearance();

  /// Saves appearance for subsequent launches.
  TaskEither<SettingsFailure, void> saveAppearance(AppAppearance appearance);
}
