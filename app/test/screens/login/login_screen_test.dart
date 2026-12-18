import 'dart:async';

import 'package:app/app/bloc/app_bloc.dart';
import 'package:app/app/settings/settings.dart';
import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/navigation/app_router.dart';
import 'package:app/screens/login/bloc/login_bloc.dart';
import 'package:app/screens/login/login_screen.dart';
import 'package:app/widgets/widgets.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:mockito/mockito.dart';

import '../../support/fake_settings_repository.dart';
import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  for (final locale in ['en', 'vi']) {
    testWidgets('renders Moneta login showcase and Google sign-in card in $locale', (tester) async {
      await _setViewport(tester, const Size(1440, 900));
      final repository = _createIdleRepository();
      final appBloc = AppBloc(repository);
      addTearDown(appBloc.close);
      final bloc = LoginBloc(repository);
      await _registerLoginBlocFactory(() => bloc);

      await pumpWithLanguage(
        tester,
        BlocProvider<AppBloc>.value(
          value: appBloc,
          child: _LoginTestApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(LoginScreen)));
      expect(find.text(l10n.app_name), findsOneWidget);
      expect(find.text(l10n.login_heroTitle), findsOneWidget);
      expect(find.text(l10n.login_heroSubtitle), findsOneWidget);
      expect(find.text(l10n.login_preview_netWorthLabel), findsOneWidget);
      expect(find.text(l10n.login_preview_netWorthValue), findsOneWidget);
      expect(find.text(l10n.login_preview_checkingAccount), findsOneWidget);
      expect(find.text(l10n.login_preview_spendingAccount), findsOneWidget);
      expect(find.text(l10n.login_preview_travelAccount), findsOneWidget);
      expect(find.text(l10n.login_feature_multiLedgerTitle), findsOneWidget);
      expect(find.text(l10n.login_feature_budgetsTitle), findsOneWidget);
      expect(find.text(l10n.login_feature_loansTitle), findsOneWidget);
      expect(find.text(l10n.login_footerWorkspace), findsOneWidget);
      expect(find.text(l10n.login_googleCardTitle), findsOneWidget);
      expect(find.text(l10n.login_googleCardDescription), findsOneWidget);
      expect(find.text(l10n.login_continueWithGoogle), findsOneWidget);
      expect(find.text(l10n.login_securityNote), findsOneWidget);

      final googleButton = tester.widget<AppButton>(find.byKey(Key(AppKeys.login.googleSignInButton)));
      expect(googleButton.isLoading, isFalse);
      expect(googleButton.onPressed, isNotNull);
    });
  }

  testWidgets('language selector and theme toggle update SettingsBloc preferences', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final repository = _createIdleRepository();
    final appBloc = AppBloc(repository);
    addTearDown(appBloc.close);
    await _registerLoginBlocFactory(() => LoginBloc(repository));
    final settingsBloc = SettingsBloc(FakeSettingsRepository())..add(const SettingsEvent.loaded());
    addTearDown(settingsBloc.close);

    await tester.pumpWidget(
      BlocProvider<SettingsBloc>.value(
        value: settingsBloc,
        child: BlocProvider<AppBloc>.value(
          value: appBloc,
          child: BlocBuilder<SettingsBloc, SettingsState>(
            buildWhen: (previous, current) =>
                previous.language != current.language || previous.appearance != current.appearance,
            builder: (context, state) => _LoginTestApp(
              locale: state.language == Language.vietnamese ? const Locale('vi') : const Locale('en'),
              themeMode: switch (state.appearance) {
                AppAppearance.system => ThemeMode.light,
                AppAppearance.light => ThemeMode.light,
                AppAppearance.dark => ThemeMode.dark,
              },
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.login.languageSelector)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếng Việt'));
    await tester.pumpAndSettle();
    expect(settingsBloc.state.language, Language.vietnamese);

    await tester.tap(find.byKey(Key(AppKeys.login.themeToggle)));
    await tester.pumpAndSettle();
    expect(settingsBloc.state.appearance, AppAppearance.dark);

    await tester.tap(find.byKey(Key(AppKeys.login.themeToggle)));
    await tester.pumpAndSettle();
    expect(settingsBloc.state.appearance, AppAppearance.light);
  });

  testWidgets('aligns top bar controls to the trailing edge with matching heights', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final repository = _createIdleRepository();
    final appBloc = AppBloc(repository);
    addTearDown(appBloc.close);
    await _registerLoginBlocFactory(() => LoginBloc(repository));

    await pumpWithLanguage(
      tester,
      BlocProvider<AppBloc>.value(
        value: appBloc,
        child: const _LoginTestApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final languageRect = tester.getRect(find.byKey(Key(AppKeys.login.languageSelector)));
    final themeRect = tester.getRect(find.byKey(Key(AppKeys.login.themeToggle)));

    expect(themeRect.right, 1440 - AppInsets.wideTopBar.right);
    expect(themeRect.left - languageRect.right, AppGapSize.inlineItems);
    expect(themeRect.height, languageRect.height);
  });

  testWidgets('tapping Google sign-in triggers Firebase Auth and shows loading state', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final completer = Completer<Either<SessionFailure, Session>>();
    final repository = MockSessionRepository();
    when(repository.watchStatus()).thenAnswer((_) => Stream.value(right(SessionStatus.unauthenticated)));
    when(repository.signInWithGoogle()).thenReturn(TaskEither(() => completer.future));
    final appBloc = AppBloc(repository);
    addTearDown(appBloc.close);
    final bloc = LoginBloc(repository);
    await _registerLoginBlocFactory(() => bloc);

    await pumpWithLanguage(
      tester,
      BlocProvider<AppBloc>.value(
        value: appBloc,
        child: const _LoginTestApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.login.googleSignInButton)));
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(LoginScreen)));
    final loadingButton = tester.widget<AppButton>(find.byKey(Key(AppKeys.login.googleSignInButton)));
    expect(loadingButton.isLoading, isTrue);
    expect(find.text(l10n.login_status_loading), findsOneWidget);
    verify(repository.signInWithGoogle()).called(1);

    completer.complete(const Right(Session(userId: 'uid-123')));
    await tester.pumpAndSettle();

    final idleButton = tester.widget<AppButton>(find.byKey(Key(AppKeys.login.googleSignInButton)));
    expect(idleButton.isLoading, isFalse);
  });

  testWidgets('does not show error snackbar when user cancels Google sign-in popup', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final repository = _createIdleRepository();
    when(repository.signInWithGoogle()).thenReturn(TaskEither.left(const SessionSignInCancelledFailure()));
    final appBloc = AppBloc(repository);
    addTearDown(appBloc.close);
    await _registerLoginBlocFactory(() => LoginBloc(repository));

    await pumpWithLanguage(
      tester,
      BlocProvider<AppBloc>.value(
        value: appBloc,
        child: const _LoginTestApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.login.googleSignInButton)));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    final button = tester.widget<AppButton>(find.byKey(Key(AppKeys.login.googleSignInButton)));
    expect(button.isLoading, isFalse);
  });

  for (final size in [const Size(1440, 900), const Size(840, 900), const Size(800, 1024), const Size(360, 640)]) {
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('renders without overflow at ${size.width.toInt()}x${size.height.toInt()} in $themeMode', (
        tester,
      ) async {
        await _setViewport(tester, size);
        final repository = _createIdleRepository();
        final appBloc = AppBloc(repository);
        addTearDown(appBloc.close);
        await _registerLoginBlocFactory(() => LoginBloc(repository));

        await pumpWithLanguage(
          tester,
          BlocProvider<AppBloc>.value(
            value: appBloc,
            child: _LoginTestApp(
              locale: const Locale('en'),
              themeMode: themeMode,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byKey(Key(AppKeys.login.googleSignInButton)), findsOneWidget);
      });
    }
  }

  for (final locale in ['en', 'vi']) {
    for (final failure in [
      const SessionPopupBlockedFailure(),
      const SessionUserDisabledFailure(),
      const SessionAccountExistsWithDifferentCredentialFailure(),
      const SessionDefaultFailure(type: FailureType.network),
      const SessionDefaultFailure(),
    ]) {
      testWidgets('shows one localized error for ${failure.runtimeType} (${failure.type}) in $locale', (tester) async {
        await _setViewport(tester, const Size(1440, 900));
        final repository = _createIdleRepository();
        when(repository.signInWithGoogle()).thenReturn(TaskEither.left(failure));
        final appBloc = AppBloc(repository);
        addTearDown(appBloc.close);
        await _registerLoginBlocFactory(() => LoginBloc(repository));

        await pumpWithLanguage(
          tester,
          BlocProvider<AppBloc>.value(
            value: appBloc,
            child: _LoginTestApp(
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key(AppKeys.login.googleSignInButton)));
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(tester.element(find.byType(LoginScreen)));
        final message = switch (failure) {
          SessionPopupBlockedFailure() => l10n.login_error_popupBlocked,
          SessionUserDisabledFailure() => l10n.login_error_userDisabled,
          SessionAccountExistsWithDifferentCredentialFailure() => l10n.login_error_accountExistsWithDifferentCredential,
          SessionDefaultFailure(type: FailureType.network) => l10n.common_error_network,
          _ => l10n.login_error_failed,
        };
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

/// Registers a clean test [LoginBloc] factory and tears it down automatically.
Future<void> _registerLoginBlocFactory(LoginBloc Function() factory) async {
  if (getIt.isRegistered<LoginBloc>()) {
    await getIt.unregister<LoginBloc>();
  }
  getIt.registerFactory<LoginBloc>(factory);
  addTearDown(() async {
    if (getIt.isRegistered<LoginBloc>()) {
      await getIt.unregister<LoginBloc>();
    }
  });
}

/// Creates an isolated mock repository in an unauthenticated idle state.
MockSessionRepository _createIdleRepository() {
  final mock = MockSessionRepository();
  when(mock.signInWithGoogle()).thenReturn(TaskEither.left(const SessionDefaultFailure()));
  when(mock.watchStatus()).thenAnswer((_) => Stream.value(right(SessionStatus.unauthenticated)));
  return mock;
}

/// Mounts the application router configured directly on [LoginRoute].
class _LoginTestApp extends StatefulWidget {
  const _LoginTestApp({
    required this.locale,
    required this.localizationsDelegates,
    required this.supportedLocales,
    this.themeMode = ThemeMode.light,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final Iterable<LocalizationsDelegate<dynamic>> localizationsDelegates;
  final Iterable<Locale> supportedLocales;

  @override
  State<_LoginTestApp> createState() => _LoginTestAppState();
}

class _LoginTestAppState extends State<_LoginTestApp> {
  late final router = AppRouter();

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    locale: widget.locale,
    theme: light(),
    darkTheme: dark(),
    themeMode: widget.themeMode,
    localizationsDelegates: widget.localizationsDelegates,
    supportedLocales: widget.supportedLocales,
    routerConfig: router.config(),
  );
}
