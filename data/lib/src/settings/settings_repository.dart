import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Stores device preferences outside the account credentials and user database.
@Injectable(as: SettingsRepository)
class SettingsRepositoryImpl extends SettingsRepository {
  /// Creates the device-wide preference store.
  SettingsRepositoryImpl(this._storage);

  /// Platform storage for device preferences.
  final FlutterSecureStorage _storage;

  /// Stable key outside the session namespace.
  static const _key = 'app_language';

  /// Restores a supported preference, falling back to the device language.
  @override
  TaskEither<SettingsFailure, Language> readLanguage() => safeCall(() async {
    final value = await _storage.read(key: _key);
    return Language.values.firstWhere((language) => language.name == value, orElse: () => Language.system);
  });

  /// Persists the preference without changing account credentials.
  @override
  TaskEither<SettingsFailure, void> saveLanguage(Language language) =>
      safeCall(() => _storage.write(key: _key, value: language.name));

  /// Restores appearance with a system fallback.
  @override
  TaskEither<SettingsFailure, AppAppearance> readAppearance() => safeCall(() async {
    final value = await _storage.read(key: 'app_appearance');
    return AppAppearance.values.firstWhere(
      (appearance) => appearance.name == value,
      orElse: () => AppAppearance.system,
    );
  });

  /// Persists appearance independently of language and credentials.
  @override
  TaskEither<SettingsFailure, void> saveAppearance(AppAppearance appearance) =>
      safeCall(() => _storage.write(key: 'app_appearance', value: appearance.name));

  /// Maps an unclassified [error] to a settings failure.
  @override
  SettingsFailure provideDefaultFailure(Object error) =>
      SettingsUnknownFailure(type: failureTypeFromError(error), debugMessage: error.toString());
}
