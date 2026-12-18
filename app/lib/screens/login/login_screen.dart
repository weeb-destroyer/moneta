import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../base/base.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../widgets/widgets.dart';
import 'bloc/login_bloc.dart';
import 'widgets/login_showcase_panel.dart';
import 'widgets/login_sign_in_card.dart';
import 'widgets/login_top_bar.dart';

/// Horizontal flex weight of the left product showcase column on wide screens.
const _showcaseColumnFlex = 58;

/// Horizontal flex weight of the right sign-in card column on wide screens.
const _signInColumnFlex = 42;

/// Minimum constraint height used when clamping available scroll viewport height.
const _zeroHeight = 0.0;

/// Hairline thickness for the vertical divider between desktop split columns.
const _columnDividerThickness = 1.0;

/// Sign-in screen displaying the Moneta showcase and Google sign-in entry.
@RoutePage()
class LoginScreen extends StatelessWidget {
  /// Creates the login screen.
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return BlocProvider(
      create: (_) => getIt<LoginBloc>(),
      child: BlocErrorListener<LoginBloc, LoginState>(
        messageBuilder: (context, error, _) => switch (error) {
          AppError(code: SessionPopupBlockedFailure.failureCode) => context.l10n.login_error_popupBlocked,
          AppError(code: SessionUserDisabledFailure.failureCode) => context.l10n.login_error_userDisabled,
          AppError(code: SessionAccountExistsWithDifferentCredentialFailure.failureCode) =>
            context.l10n.login_error_accountExistsWithDifferentCredential,
          AppError(type: FailureType.unknown) => context.l10n.login_error_failed,
          _ => null,
        },
        child: Scaffold(
          backgroundColor: colors.surface,
          body: AppAdaptiveLayout.builder(
            builder: (context, windowSize) {
              final isWideLayout = windowSize.isExpanded;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LoginTopBar(isWideLayout: isWideLayout),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: isWideLayout
                          ? _WideLoginBody(onGoogleSignIn: () => _handleGoogleSignIn(context))
                          : _CompactLoginBody(onGoogleSignIn: () => _handleGoogleSignIn(context)),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Dispatches a Google sign-in request to [LoginBloc].
  void _handleGoogleSignIn(BuildContext context) {
    context.read<LoginBloc>().add(const LoginEvent.googleSignInRequested());
  }
}

/// Two-column desktop layout pairing the product showcase with the sign-in card.
class _WideLoginBody extends StatelessWidget {
  /// Creates the desktop split-screen body.
  const _WideLoginBody({required this.onGoogleSignIn});

  /// Callback invoked when the user presses the Google sign-in button.
  final VoidCallback onGoogleSignIn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: _showcaseColumnFlex,
          child: ColoredBox(
            color: colors.surfaceContainerLowest,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final minContentHeight = (constraints.maxHeight - AppInsets.desktopPage.vertical).clamp(
                  _zeroHeight,
                  double.infinity,
                );
                return SingleChildScrollView(
                  padding: AppInsets.desktopPage,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minContentHeight, maxWidth: loginShowcaseMaxWidth),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LoginShowcasePanel(isWideLayout: true),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [AppGaps.majorSections, LoginWorkspaceFooter()],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        VerticalDivider(
          width: _columnDividerThickness,
          thickness: _columnDividerThickness,
          color: colors.outlineVariant,
        ),
        Expanded(
          flex: _signInColumnFlex,
          child: ColoredBox(
            color: colors.surface,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final minContentHeight = (constraints.maxHeight - AppInsets.panel.vertical).clamp(
                  _zeroHeight,
                  double.infinity,
                );
                return SingleChildScrollView(
                  padding: AppInsets.panel,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minContentHeight),
                    child: Center(child: LoginSignInCard(onGoogleSignIn: onGoogleSignIn, compact: false)),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Stacked tablet and mobile layout prioritizing the sign-in card above the showcase.
class _CompactLoginBody extends StatelessWidget {
  /// Creates the compact stacked body.
  const _CompactLoginBody({required this.onGoogleSignIn});

  /// Callback invoked when the user presses the Google sign-in button.
  final VoidCallback onGoogleSignIn;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppInsets.mobilePage,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: loginShowcaseMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(child: LoginSignInCard(onGoogleSignIn: onGoogleSignIn, compact: true)),
              AppGaps.majorSections,
              const LoginShowcasePanel(isWideLayout: false),
              AppGaps.majorSections,
              const LoginWorkspaceFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
