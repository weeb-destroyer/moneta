import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/settings/settings.dart';
import '../../base/base.dart';
import '../../constants/constants.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../widgets/widgets.dart';
import '../login/widgets/login_brand_badge.dart';
import 'bloc/home_bloc.dart';

/// Hairline thickness for dividers and card borders.
const _hairlineWidth = 1.0;

/// Square size of the signed-in user's avatar badge.
const _avatarSize = 56.0;

/// Size of the fallback account icon inside the avatar circle.
const _avatarIconSize = 24.0;

/// Subtle shadow opacity applied beneath the account card.
const _cardShadowAlpha = 0.06;

/// Blur radius for the account card drop shadow.
const _cardShadowBlurRadius = 24.0;

/// Vertical offset for the account card drop shadow.
const _cardShadowOffsetY = 8.0;

/// Minimum constraint height used when centering the home account card.
const _zeroHeight = 0.0;

/// Authenticated landing screen showing the active Firebase account and sign-out action.
@RoutePage()
class HomeScreen extends StatelessWidget {
  /// Creates the authenticated home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return BlocProvider(
      create: (_) => getIt<HomeBloc>()..add(const HomeEvent.started()),
      child: BlocErrorListener<HomeBloc, HomeState>(
        messageBuilder: (context, error, _) =>
            error.type == FailureType.network ? null : context.l10n.home_signOutError,
        child: Scaffold(
          backgroundColor: colors.surface,
          body: AppAdaptiveLayout.builder(
            builder: (context, windowSize) {
              final isWideLayout = windowSize.isExpanded;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeTopBar(isWideLayout: isWideLayout),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final padding = isWideLayout ? AppInsets.desktopPage : AppInsets.mobilePage;
                          final minContentHeight = (constraints.maxHeight - padding.vertical).clamp(
                            _zeroHeight,
                            double.infinity,
                          );

                          return SingleChildScrollView(
                            padding: padding,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: minContentHeight),
                              child: const Center(child: _HomeAccountCard()),
                            ),
                          );
                        },
                      ),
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
}

/// Maximum fraction of top bar width allocated to the language selector button.
const _languageSelectorMaxWidthFraction = 0.5;

/// Top bar displayed across the home screen with brand wordmark and preferences.
class _HomeTopBar extends StatelessWidget {
  /// Creates the home top bar.
  const _HomeTopBar({required this.isWideLayout});

  /// Whether the surrounding viewport uses the expanded desktop layout.
  final bool isWideLayout;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(
            bottom: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.topBarHeight),
              child: Padding(
                padding: isWideLayout ? AppInsets.wideTopBar : AppInsets.topBar,
                child: LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      const LoginBrandBadge(compact: true),
                      AppGaps.inlineItems,
                      Expanded(
                        child: Text(
                          context.l10n.app_name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleLarge?.bold.copyWith(color: colors.onSurface),
                        ),
                      ),
                      AppGaps.inlineItems,
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: constraints.maxWidth * _languageSelectorMaxWidthFraction),
                        child: const _HomeLanguageButton(),
                      ),
                      AppGaps.inlineItems,
                      const _HomeThemeToggleButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
        ],
      ),
    );
  }
}

/// Compact language selector rendered in the home top bar.
class _HomeLanguageButton extends StatelessWidget {
  /// Creates the language selector button.
  const _HomeLanguageButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return BlocSelector<SettingsBloc, SettingsState, (Language, bool)>(
      selector: (state) => (state.language, state.isLoading || state.isInitial),
      builder: (context, selection) {
        final (language, busy) = selection;
        return OutlinedButton(
          onPressed: busy ? null : () => showLanguagePicker(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.onSurface,
            backgroundColor: colors.surfaceContainerLowest,
            side: BorderSide(color: colors.outlineVariant),
            shape: const RoundedRectangleBorder(borderRadius: AppCorner.compactControl),
            minimumSize: const Size(0, AppSize.buttonHeight),
            padding: AppInsets.compactControl,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(context.l10n.languageLabel(language), maxLines: 1, overflow: TextOverflow.ellipsis)),
              AppGaps.inlineItems,
              Icon(LucideIcons.chevronDown, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
            ],
          ),
        );
      },
    );
  }
}

/// Compact theme toggle rendered in the home top bar.
class _HomeThemeToggleButton extends StatelessWidget {
  /// Creates the theme toggle button.
  const _HomeThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visualHeight = AppSize.buttonHeight + Theme.of(context).visualDensity.baseSizeAdjustment.dy;
    return BlocSelector<SettingsBloc, SettingsState, bool>(
      selector: (state) => state.isLoading || state.isInitial,
      builder: (context, busy) {
        return IconButton.outlined(
          tooltip: isDark ? context.l10n.appearance_switchToLight : context.l10n.appearance_switchToDark,
          onPressed: busy
              ? null
              : () => context.read<SettingsBloc>().add(
                  SettingsEvent.appearanceChanged(isDark ? AppAppearance.light : AppAppearance.dark),
                ),
          style: IconButton.styleFrom(
            foregroundColor: colors.onSurfaceVariant,
            backgroundColor: colors.surfaceContainerLowest,
            side: BorderSide(color: colors.outlineVariant),
            shape: const RoundedRectangleBorder(borderRadius: AppCorner.compactControl),
            minimumSize: Size.square(visualHeight),
            padding: EdgeInsets.zero,
          ),
          icon: Icon(isDark ? LucideIcons.moon : LucideIcons.sun, size: AppSize.smallIconSize),
        );
      },
    );
  }
}

/// Centered card presenting the signed-in Firebase account summary and sign-out action.
class _HomeAccountCard extends StatelessWidget {
  /// Creates the home account card.
  const _HomeAccountCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: AppCorner.panel,
          border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: _cardShadowAlpha),
              blurRadius: _cardShadowBlurRadius,
              offset: const Offset(0, _cardShadowOffsetY),
            ),
          ],
        ),
        child: Padding(
          padding: AppInsets.featureCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.home_welcomeTitle, style: context.textTheme.headlineSmall?.bold),
              AppGaps.items,
              Text(
                l10n.home_welcomeSubtitle,
                style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              AppGaps.sections,
              Text(
                l10n.home_accountSectionTitle,
                style: context.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              AppGaps.items,
              const _AccountProfileRow(),
              AppGaps.sections,
              BlocSelector<HomeBloc, HomeState, bool>(
                selector: (state) => state.isSigningOut,
                builder: (context, isSigningOut) {
                  return AppButton(
                    key: Key(AppKeys.home.signOutButton),
                    variant: AppButtonVariant.secondary,
                    tone: AppButtonTone.danger,
                    icon: const Icon(LucideIcons.logOut, size: AppSize.smallIconSize),
                    isLoading: isSigningOut,
                    label: l10n.home_signOut,
                    loadingLabel: l10n.home_signingOut,
                    onPressed: () => context.read<HomeBloc>().add(const HomeEvent.signOutRequested()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Renders the signed-in user's avatar, display name, and email address.
class _AccountProfileRow extends StatelessWidget {
  /// Creates the account profile summary row.
  const _AccountProfileRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return BlocSelector<HomeBloc, HomeState, Session?>(
      selector: (state) => state.session,
      builder: (context, session) {
        final displayName = session?.displayName ?? l10n.home_defaultUserName;
        final email = session?.email;
        final photoUrl = session?.photoUrl;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: AppCorner.compactControl,
            border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
          ),
          child: Padding(
            padding: AppInsets.card,
            child: Row(
              children: [
                _UserAvatar(photoUrl: photoUrl),
                AppGaps.mediaContent,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.bold,
                      ),
                      if (email != null) ...[
                        AppGaps.textPair,
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Circular profile image with graceful fallback to a themed user glyph.
class _UserAvatar extends StatelessWidget {
  /// Creates an avatar displaying [photoUrl] when available.
  const _UserAvatar({required this.photoUrl});

  /// Remote profile image URL for the signed-in account.
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    if (url == null) {
      return const _AvatarFallback();
    }

    return ClipOval(
      child: Image.network(
        url,
        width: _avatarSize,
        height: _avatarSize,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _AvatarFallback(),
      ),
    );
  }
}

/// Neutral themed circle icon shown when no profile picture is available.
class _AvatarFallback extends StatelessWidget {
  /// Creates the fallback avatar widget.
  const _AvatarFallback();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return SizedBox.square(
      dimension: _avatarSize,
      child: DecoratedBox(
        decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
        child: Icon(LucideIcons.user, size: _avatarIconSize, color: colors.onPrimaryContainer),
      ),
    );
  }
}
