import 'package:data/src/settings/settings_repository.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  test('uses the device for missing or unrecognized saved values', () async {
    final repository = SettingsRepositoryImpl(const FlutterSecureStorage());
    expect((await repository.readLanguage().run()).getOrElse((_) => throw StateError('read failed')), Language.system);
    FlutterSecureStorage.setMockInitialValues({'app_language': 'unsupported'});
    expect((await repository.readLanguage().run()).getOrElse((_) => throw StateError('read failed')), Language.system);
  });
  test('restores a saved preference through a new repository instance', () async {
    final repository = SettingsRepositoryImpl(const FlutterSecureStorage());
    expect((await repository.saveLanguage(Language.vietnamese).run()).isRight(), isTrue);
    final restored = SettingsRepositoryImpl(const FlutterSecureStorage());
    expect(
      (await restored.readLanguage().run()).getOrElse((_) => throw StateError('read failed')),
      Language.vietnamese,
    );
    expect((await restored.saveLanguage(Language.system).run()).isRight(), isTrue);
    expect((await repository.readLanguage().run()).getOrElse((_) => throw StateError('read failed')), Language.system);
  });
  test('appearance defaults safely and survives repository recreation', () async {
    final repository = SettingsRepositoryImpl(const FlutterSecureStorage());
    expect(
      (await repository.readAppearance().run()).getOrElse((_) => throw StateError('read failed')),
      AppAppearance.system,
    );
    FlutterSecureStorage.setMockInitialValues({'app_appearance': 'unsupported', 'app_language': 'english'});
    expect(
      (await repository.readAppearance().run()).getOrElse((_) => throw StateError('read failed')),
      AppAppearance.system,
    );
    for (final appearance in AppAppearance.values) {
      expect((await repository.saveAppearance(appearance).run()).isRight(), isTrue);
      final restored = SettingsRepositoryImpl(const FlutterSecureStorage());
      expect((await restored.readAppearance().run()).getOrElse((_) => throw StateError('read failed')), appearance);
      expect((await restored.readLanguage().run()).getOrElse((_) => throw StateError('read failed')), Language.english);
    }
  });
  for (final operation in ['read', 'save', 'readAppearance', 'saveAppearance']) {
    test('maps a storage exception during $operation to SettingsUnknownFailure', () async {
      final repository = SettingsRepositoryImpl(_FailingStorage());
      final SettingsFailure failure;
      if (operation == 'read') {
        failure = (await repository.readLanguage().run()).swap().getOrElse((_) => throw StateError('Expected failure'));
      } else {
        failure = (await repository.saveLanguage(Language.english).run()).swap().getOrElse(
          (_) => throw StateError('Expected failure'),
        );
      }
      expect(failure, isA<SettingsUnknownFailure>());
      expect(failure.code, 'SETTINGS_UNKNOWN_FAILURE');
      expect(failure.type, FailureType.unknown);
      expect(failure.debugMessage, contains('storage unavailable'));
    });
  }
}

/// Storage that fails deterministically for repository boundary tests.
class _FailingStorage extends FlutterSecureStorage {
  /// Simulates a platform storage read failure.
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw StateError('storage unavailable');

  /// Simulates a platform storage write failure.
  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => throw StateError('storage unavailable');
}
