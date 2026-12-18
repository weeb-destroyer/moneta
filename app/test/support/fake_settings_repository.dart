import 'package:app/app/settings/bloc/settings_bloc.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

/// In-memory language preference with controllable persistence errors.
class FakeSettingsRepository extends SettingsRepository {
  /// Maps an unexpected fake storage failure.
  @override
  SettingsFailure provideDefaultFailure(Object error) => SettingsUnknownFailure(debugMessage: error.toString());

  /// Current persisted preference.
  Language language = Language.system;

  /// Current persisted appearance.
  AppAppearance appearance = AppAppearance.system;

  @override
  TaskEither<SettingsFailure, AppAppearance> readAppearance() =>
      TaskEither(() async => fail ? const Left(SettingsUnknownFailure()) : Right(appearance));

  @override
  TaskEither<SettingsFailure, void> saveAppearance(AppAppearance value) => TaskEither(() async {
    if (fail) return const Left(SettingsUnknownFailure());
    appearance = value;
    return const Right(null);
  });

  /// Whether storage operations fail.
  bool fail = false;
  @override
  TaskEither<SettingsFailure, Language> readLanguage() =>
      TaskEither(() async => fail ? const Left(SettingsUnknownFailure()) : Right(language));
  @override
  TaskEither<SettingsFailure, void> saveLanguage(Language value) => TaskEither(() async {
    if (fail) return const Left(SettingsUnknownFailure());
    language = value;
    return const Right(null);
  });
}

/// Supplies the app-wide language scope to isolated screen tests.
Future<void> pumpWithLanguage(WidgetTester tester, Widget child) => tester.pumpWidget(
  BlocProvider(create: (_) => SettingsBloc(FakeSettingsRepository())..add(const SettingsEvent.loaded()), child: child),
);
