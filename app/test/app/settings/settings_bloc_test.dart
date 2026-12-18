import 'package:app/app/settings/bloc/settings_bloc.dart';
import 'package:app/base/base.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../support/fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository repository;
  setUp(() => repository = FakeSettingsRepository());
  blocTest<SettingsBloc, SettingsState>(
    'restores a persisted language',
    build: () {
      repository.language = Language.vietnamese;
      return SettingsBloc(repository);
    },
    act: (bloc) => bloc.add(const SettingsEvent.loaded()),
    expect: () => [
      const SettingsState(status: AppStatus.loading),
      const SettingsState(status: AppStatus.success, language: Language.vietnamese),
    ],
  );
  blocTest<SettingsBloc, SettingsState>(
    'saves English and follows the device again',
    build: () => SettingsBloc(repository),
    act: (bloc) async {
      bloc.add(const SettingsEvent.languageChanged(Language.english));
      await bloc.stream.firstWhere((state) => state.isSuccess);
      bloc.add(const SettingsEvent.languageChanged(Language.system));
    },
    expect: () => [
      const SettingsState(status: AppStatus.loading),
      const SettingsState(status: AppStatus.success, language: Language.english),
      const SettingsState(status: AppStatus.loading, language: Language.english),
      const SettingsState(status: AppStatus.success),
    ],
    verify: (_) => expect(repository.language, Language.system),
  );
  blocTest<SettingsBloc, SettingsState>(
    'preserves language on failure and clears stale errors on retry',
    build: () {
      repository.fail = true;
      return SettingsBloc(repository);
    },
    act: (bloc) async {
      bloc.add(const SettingsEvent.languageChanged(Language.english));
      await bloc.stream.firstWhere((state) => state.isFailure);
      repository.fail = false;
      bloc.add(const SettingsEvent.languageChanged(Language.english));
    },
    expect: () => [
      const SettingsState(status: AppStatus.loading),
      const SettingsState(status: AppStatus.failure, error: AppError(FailureType.unknown)),
      const SettingsState(status: AppStatus.loading),
      const SettingsState(status: AppStatus.success, language: Language.english),
    ],
  );
  blocTest<SettingsBloc, SettingsState>(
    'restores both persisted preferences',
    build: () {
      repository.language = Language.english;
      repository.appearance = AppAppearance.dark;
      return SettingsBloc(repository);
    },
    act: (bloc) => bloc.add(const SettingsEvent.loaded()),
    expect: () => [
      const SettingsState(status: AppStatus.loading),
      const SettingsState(status: AppStatus.success, language: Language.english, appearance: AppAppearance.dark),
    ],
  );
  blocTest<SettingsBloc, SettingsState>(
    'preserves appearance on failure and clears error on retry',
    build: () {
      repository.fail = true;
      return SettingsBloc(repository);
    },
    act: (bloc) async {
      bloc.add(const SettingsEvent.appearanceChanged(AppAppearance.dark));
      await bloc.stream.firstWhere((state) => state.isFailure);
      repository.fail = false;
      bloc.add(const SettingsEvent.appearanceChanged(AppAppearance.dark));
      await bloc.stream.firstWhere((state) => state.isSuccess);
      bloc.add(const SettingsEvent.appearanceChanged(AppAppearance.system));
    },
    expect: () => [
      const SettingsState(status: AppStatus.loading),
      const SettingsState(status: AppStatus.failure, error: AppError(FailureType.unknown)),
      const SettingsState(status: AppStatus.loading),
      const SettingsState(status: AppStatus.success, appearance: AppAppearance.dark),
      const SettingsState(status: AppStatus.loading, appearance: AppAppearance.dark),
      const SettingsState(status: AppStatus.success),
    ],
    verify: (_) => expect(repository.appearance, AppAppearance.system),
  );
}
