import 'dart:async';

import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/screens/home/bloc/home_bloc.dart';
import 'package:app/screens/home/home_screen.dart';
import 'package:app/widgets/widgets.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../support/fake_settings_repository.dart';
import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  const activeSession = Session(userId: 'uid-123', email: 'alice@moneta.app', displayName: 'Alice Nguyen');

  for (final locale in ['en', 'vi']) {
    testWidgets('renders signed-in account details and sign-out button in $locale', (tester) async {
      await _setViewport(tester, const Size(1440, 900));
      final repository = MockSessionRepository();
      when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
      when(repository.revoke()).thenReturn(TaskEither.right(unit));
      await _registerHomeBlocFactory(() => HomeBloc(repository));

      await pumpWithLanguage(
        tester,
        MaterialApp(
          locale: Locale(locale),
          theme: light(),
          darkTheme: dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
      expect(find.text(l10n.home_welcomeTitle), findsOneWidget);
      expect(find.text(l10n.home_accountSectionTitle), findsOneWidget);
      expect(find.text('Alice Nguyen'), findsOneWidget);
      expect(find.text('alice@moneta.app'), findsOneWidget);
      expect(find.text(l10n.home_signOut), findsOneWidget);

      final signOutButton = tester.widget<AppButton>(find.byKey(Key(AppKeys.home.signOutButton)));
      expect(signOutButton.isLoading, isFalse);
      expect(signOutButton.onPressed, isNotNull);
    });
  }

  testWidgets('disables sign-out button and displays loading label while signing out', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final completer = Completer<Either<SessionFailure, Unit>>();
    final repository = MockSessionRepository();
    when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
    when(repository.revoke()).thenReturn(TaskEither(() => completer.future));
    await _registerHomeBlocFactory(() => HomeBloc(repository));

    await pumpWithLanguage(
      tester,
      MaterialApp(
        locale: const Locale('en'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.home.signOutButton)));
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final loadingButton = tester.widget<AppButton>(find.byKey(Key(AppKeys.home.signOutButton)));
    expect(loadingButton.isLoading, isTrue);
    expect(find.text(l10n.home_signingOut), findsOneWidget);
    verify(repository.revoke()).called(1);

    completer.complete(right(unit));
    await tester.pumpAndSettle();

    final idleButton = tester.widget<AppButton>(find.byKey(Key(AppKeys.home.signOutButton)));
    expect(idleButton.isLoading, isFalse);
  });

  for (final locale in ['en', 'vi']) {
    for (final failure in [const SessionDefaultFailure(type: FailureType.network), const SessionDefaultFailure()]) {
      testWidgets('shows one localized error on sign-out failure (${failure.type}) in $locale', (tester) async {
        await _setViewport(tester, const Size(1440, 900));
        final repository = MockSessionRepository();
        when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
        when(repository.revoke()).thenReturn(TaskEither.left(failure));
        await _registerHomeBlocFactory(() => HomeBloc(repository));

        await pumpWithLanguage(
          tester,
          MaterialApp(
            locale: Locale(locale),
            theme: light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(Key(AppKeys.home.signOutButton)));
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
        final message = failure.type == FailureType.network ? l10n.common_error_network : l10n.home_signOutError;
        expect(find.text(message), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
      });
    }
  }
}

/// Configures the test viewport size and restores it after each test.
Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

/// Registers a clean test [HomeBloc] factory and tears it down automatically.
Future<void> _registerHomeBlocFactory(HomeBloc Function() factory) async {
  if (getIt.isRegistered<HomeBloc>()) {
    await getIt.unregister<HomeBloc>();
  }
  getIt.registerFactory<HomeBloc>(factory);
  addTearDown(() async {
    if (getIt.isRegistered<HomeBloc>()) {
      await getIt.unregister<HomeBloc>();
    }
  });
}
