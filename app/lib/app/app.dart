// ignore_for_file: app_lints/avoid_hardcoded_strings_in_widgets

import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../base/base.dart';
import '../di/injection.dart';
import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n.dart';
import '../layout/layout.dart';
import '../navigation/app_router.dart';
import '../widgets/widgets.dart';
import 'bloc/app_bloc.dart';
import 'settings/bloc/settings_bloc.dart';

/// The root widget that configures application-wide behavior and navigation.
class App extends StatelessWidget {
  /// Creates the application root.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final router = getIt<AppRouter>();

    return BlocProvider(
      create: (_) => getIt<SettingsBloc>()..add(const SettingsEvent.loaded()),
      child: BlocProvider(
        create: (_) => getIt<AppBloc>()..add(const AppEvent.started()),
        child: BlocSelector<SettingsBloc, SettingsState, (Language, AppAppearance)>(
          selector: (state) => (state.language, state.appearance),
          builder: (context, preferences) {
            return MaterialApp.router(
              actions: {
                EditableTextTapOutsideIntent: CallbackAction<EditableTextTapOutsideIntent>(
                  onInvoke: (intent) {
                    intent.focusNode.unfocus();
                    return null;
                  },
                ),
              },
              locale: switch (preferences.$1) {
                Language.system => null,
                Language.vietnamese => const Locale('vi'),
                Language.english => const Locale('en'),
              },
              themeMode: switch (preferences.$2) {
                AppAppearance.system => ThemeMode.system,
                AppAppearance.light => ThemeMode.light,
                AppAppearance.dark => ThemeMode.dark,
              },
              theme: light(),
              darkTheme: dark(),
              routerConfig: router.config(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => GlobalLoadingOverlay(
                controller: getIt<GlobalLoadingController>(),
                child: BlocListener<AppBloc, AppState>(
                  listenWhen: (previous, current) => previous.authStatus != current.authStatus,
                  listener: (context, state) async {
                    switch (state.authStatus) {
                      case AppAuthStatus.initial:
                        break;
                      case AppAuthStatus.authenticated:
                        await router.replaceAll([const HomeRoute()]);
                      case AppAuthStatus.unauthenticated:
                        await router.replaceAll([const LoginRoute()]);
                      case AppAuthStatus.sessionExpired:
                        await router.replaceAll([const LoginRoute()]);
                    }
                    if (state.authStatus == AppAuthStatus.sessionExpired) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(context.l10n.app_error_sessionExpired)));
                        }
                      });
                    }
                  },
                  child: BlocErrorListener<SettingsBloc, SettingsState>(
                    messageBuilder: (context, error, _) =>
                        error.type == FailureType.network ? null : context.l10n.settings_error,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
