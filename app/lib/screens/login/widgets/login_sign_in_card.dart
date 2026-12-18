import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../bloc/login_bloc.dart';
import 'google_logo.dart';
import 'login_brand_badge.dart';

/// Hairline border width for the sign-in card container.
const _cardBorderWidth = 1.0;

/// Alpha for the subtle horizontal divider above the security note.
const _subtleDividerAlpha = 0.55;

/// Subtle shadow opacity applied beneath the sign-in card on elevated surfaces.
const _cardShadowAlpha = 0.06;

/// Blur radius for the sign-in card drop shadow.
const _cardShadowBlurRadius = 24.0;

/// Vertical offset for the sign-in card drop shadow.
const _cardShadowOffsetY = 8.0;

/// Centered Google sign-in card rendered in the login screen action column.
class LoginSignInCard extends StatelessWidget {
  /// Creates the sign-in card.
  const LoginSignInCard({required this.onGoogleSignIn, required this.compact, super.key});

  /// Callback invoked when the user activates the Google sign-in action.
  final VoidCallback onGoogleSignIn;

  /// Whether tighter internal padding should be used for compact viewports.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final cardPadding = compact ? AppInsets.featureCard : AppInsets.panel;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: AppCorner.panel,
          border: Border.all(color: colors.outlineVariant, width: _cardBorderWidth),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: _cardShadowAlpha),
              blurRadius: _cardShadowBlurRadius,
              offset: const Offset(0, _cardShadowOffsetY),
            ),
          ],
        ),
        child: Padding(
          padding: cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(alignment: AlignmentDirectional.centerStart, child: LoginBrandBadge()),
              AppGaps.sections,
              Text(l10n.login_googleCardTitle, style: context.textTheme.headlineSmall?.bold),
              AppGaps.items,
              Text(
                l10n.login_googleCardDescription,
                style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              AppGaps.sections,
              BlocSelector<LoginBloc, LoginState, bool>(
                selector: (state) => state.isLoading,
                builder: (context, isLoading) {
                  return AppButton(
                    key: Key(AppKeys.login.googleSignInButton),
                    variant: AppButtonVariant.secondary,
                    icon: const GoogleLogo(),
                    isLoading: isLoading,
                    label: l10n.login_continueWithGoogle,
                    loadingLabel: l10n.login_status_loading,
                    onPressed: onGoogleSignIn,
                  );
                },
              ),
              Padding(
                padding: AppInsets.sectionDivider,
                child: Divider(color: colors.outlineVariant.withValues(alpha: _subtleDividerAlpha)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.shieldCheck, size: AppSize.smallIconSize, color: colors.primary),
                  AppGaps.inlineItems,
                  Flexible(
                    child: Text(
                      l10n.login_securityNote,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
