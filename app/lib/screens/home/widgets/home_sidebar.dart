import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/settings/settings.dart';
import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../../login/widgets/login_brand_badge.dart';
import '../bloc/home_bloc.dart';

/// Hairline thickness for dividers and control borders.
const _hairlineWidth = 1.0;

/// Single-line cap for compact sidebar labels.
const _singleLine = 1;

/// Minimum width constraint allowing buttons to size to their container.
const _zeroWidth = 0.0;

/// Persistent desktop sidebar or mobile drawer showing workspace navigation and account controls.
class HomeSidebar extends StatelessWidget {
  /// Creates the authenticated workspace sidebar.
  const HomeSidebar({this.onDestinationSelected, super.key});

  /// Optional callback invoked after selecting a navigation destination (for closing a drawer).
  final VoidCallback? onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SidebarBrandHeader(),
            Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            Expanded(
              child: ListView(
                padding: AppInsets.sidebarNav,
                children: [
                  for (final section in HomeSection.values) ...[
                    _SidebarNavItem(section: section, onSelected: onDestinationSelected),
                    if (section != HomeSection.values.last) AppGaps.textPair,
                  ],
                ],
              ),
            ),
            Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            const _SidebarFooter(),
          ],
        ),
      ),
    );
  }
}

/// Returns the localized label for a [HomeSection].
String homeSectionLabel(BuildContext context, HomeSection section) {
  final l10n = context.l10n;
  return switch (section) {
    HomeSection.overview => l10n.home_nav_overview,
    HomeSection.ledger => l10n.home_nav_ledger,
    HomeSection.reports => l10n.home_nav_reports,
    HomeSection.loans => l10n.home_nav_loans,
    HomeSection.reminders => l10n.home_nav_reminders,
    HomeSection.settings => l10n.home_nav_settings,
  };
}

/// Brand logo and wordmark displayed at the top of the sidebar.
class _SidebarBrandHeader extends StatelessWidget {
  /// Creates the sidebar brand header.
  const _SidebarBrandHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSize.topBarHeight),
      child: Padding(
        padding: AppInsets.sidebarHeader,
        child: Row(
          children: [
            const LoginBrandBadge(compact: true),
            AppGaps.inlineControl,
            Expanded(
              child: Text(
                context.l10n.app_name,
                maxLines: _singleLine,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleLarge?.bold.copyWith(color: colors.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single destination item inside the sidebar navigation list.
class _SidebarNavItem extends StatelessWidget {
  /// Creates a navigation item for [section].
  const _SidebarNavItem({required this.section, this.onSelected});

  /// Destination represented by this item.
  final HomeSection section;

  /// Optional callback invoked after switching sections.
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return BlocSelector<HomeBloc, HomeState, bool>(
      selector: (state) => state.activeSection == section,
      builder: (context, isSelected) {
        final foregroundColor = isSelected ? colors.primary : colors.onSurfaceVariant;
        final textColor = isSelected ? colors.primary : colors.onSurface;
        final textStyle = isSelected
            ? context.textTheme.bodyMedium?.semiBold.copyWith(color: textColor)
            : context.textTheme.bodyMedium?.copyWith(color: textColor);

        return Material(
          color: isSelected ? colors.primaryContainer : colors.surfaceContainerLow,
          borderRadius: AppCorner.navItem,
          child: InkWell(
            borderRadius: AppCorner.navItem,
            onTap: () {
              context.read<HomeBloc>().add(HomeEvent.sectionSelected(section));
              onSelected?.call();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.buttonHeight),
              child: Padding(
                padding: AppInsets.sidebarNavItem,
                child: Row(
                  children: [
                    Icon(_iconForSection(section), size: AppSize.navIconSize, color: foregroundColor),
                    AppGaps.inlineControl,
                    Expanded(
                      child: Text(
                        homeSectionLabel(context, section),
                        maxLines: _singleLine,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Resolves the Lucide glyph representing [section].
  IconData _iconForSection(HomeSection section) => switch (section) {
    HomeSection.overview => LucideIcons.layoutGrid,
    HomeSection.ledger => LucideIcons.bookOpen,
    HomeSection.reports => LucideIcons.pieChart,
    HomeSection.loans => LucideIcons.landmark,
    HomeSection.reminders => LucideIcons.bellRing,
    HomeSection.settings => LucideIcons.settings,
  };
}

/// Bottom sidebar region holding currency, language, appearance, and account sign-out controls.
class _SidebarFooter extends StatelessWidget {
  /// Creates the sidebar footer.
  const _SidebarFooter();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Padding(
      padding: AppInsets.sidebarFooter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Expanded(child: _SidebarCurrencyButton()),
              AppGaps.inlineItems,
              Expanded(child: _SidebarLanguageButton()),
            ],
          ),
          AppGaps.items,
          const _SidebarThemeToggleButton(),
          Padding(
            padding: AppInsets.compactDivider,
            child: Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
          ),
          const _SidebarAccountRow(),
        ],
      ),
    );
  }
}

/// Read-only display currency selector disabled in Phase 1.
class _SidebarCurrencyButton extends StatelessWidget {
  /// Creates the disabled currency selector button.
  const _SidebarCurrencyButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return OutlinedButton(
      key: Key(AppKeys.home.currencySelector),
      onPressed: null,
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.surfaceContainerLowest,
        side: BorderSide(color: colors.outlineVariant),
        shape: const RoundedRectangleBorder(borderRadius: AppCorner.compactControl),
        minimumSize: const Size(_zeroWidth, AppSize.buttonHeight),
        padding: AppInsets.segmentedTab,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.home_currencyDisplay,
              maxLines: _singleLine,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.medium,
            ),
          ),
          AppGaps.tightInlineItems,
          const Icon(LucideIcons.chevronDown, size: AppSize.smallIconSize),
        ],
      ),
    );
  }
}

/// Interactive language picker trigger inside the sidebar footer.
class _SidebarLanguageButton extends StatelessWidget {
  /// Creates the sidebar language selector button.
  const _SidebarLanguageButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return BlocSelector<SettingsBloc, SettingsState, (Language, bool)>(
      selector: (state) => (state.language, state.isLoading || state.isInitial),
      builder: (context, selection) {
        final (language, busy) = selection;
        return OutlinedButton(
          key: Key(AppKeys.home.languageSelector),
          onPressed: busy ? null : () => showLanguagePicker(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.onSurface,
            backgroundColor: colors.surfaceContainerLowest,
            side: BorderSide(color: colors.outlineVariant),
            shape: const RoundedRectangleBorder(borderRadius: AppCorner.compactControl),
            minimumSize: const Size(_zeroWidth, AppSize.buttonHeight),
            padding: AppInsets.segmentedTab,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.languageLabel(language),
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.medium.copyWith(color: colors.onSurface),
                ),
              ),
              AppGaps.tightInlineItems,
              Icon(LucideIcons.chevronDown, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
            ],
          ),
        );
      },
    );
  }
}

/// Full-width appearance toggle row inside the sidebar footer.
class _SidebarThemeToggleButton extends StatelessWidget {
  /// Creates the sidebar theme toggle button.
  const _SidebarThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocSelector<SettingsBloc, SettingsState, bool>(
      selector: (state) => state.isLoading || state.isInitial,
      builder: (context, busy) {
        return OutlinedButton(
          key: Key(AppKeys.home.themeToggle),
          onPressed: busy
              ? null
              : () => context.read<SettingsBloc>().add(
                  SettingsEvent.appearanceChanged(isDark ? AppAppearance.light : AppAppearance.dark),
                ),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.onSurface,
            backgroundColor: colors.surfaceContainerLowest,
            side: BorderSide(color: colors.outlineVariant),
            shape: const RoundedRectangleBorder(borderRadius: AppCorner.compactControl),
            minimumSize: const Size(_zeroWidth, AppSize.buttonHeight),
            padding: AppInsets.compactControl,
          ),
          child: Row(
            children: [
              Icon(isDark ? LucideIcons.moon : LucideIcons.sun, size: AppSize.smallIconSize, color: colors.primary),
              AppGaps.inlineItems,
              Expanded(
                child: Text(
                  l10n.appearance_title,
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.medium.copyWith(color: colors.onSurface),
                ),
              ),
              AppGaps.inlineItems,
              Text(
                isDark ? l10n.appearance_dark : l10n.appearance_light,
                maxLines: _singleLine,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Signed-in user identity summary paired with the sign-out icon action.
class _SidebarAccountRow extends StatelessWidget {
  /// Creates the sidebar account row.
  const _SidebarAccountRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return BlocSelector<HomeBloc, HomeState, (Session?, bool)>(
      selector: (state) => (state.session, state.isSigningOut),
      builder: (context, selection) {
        final (session, isSigningOut) = selection;
        final displayName = session?.displayName ?? l10n.home_defaultUserName;
        final email = session?.email;

        return Row(
          children: [
            _SidebarUserAvatar(displayName: displayName, photoUrl: session?.photoUrl),
            AppGaps.inlineControl,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    displayName,
                    maxLines: _singleLine,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.semiBold.copyWith(color: colors.onSurface),
                  ),
                  if (email != null) ...[
                    Text(
                      email,
                      maxLines: _singleLine,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              key: Key(AppKeys.home.signOutButton),
              tooltip: isSigningOut ? l10n.home_signingOut : l10n.home_signOut,
              onPressed: isSigningOut ? null : () => context.read<HomeBloc>().add(const HomeEvent.signOutRequested()),
              icon: isSigningOut
                  ? const AppProgressIndicator()
                  : Icon(LucideIcons.logOut, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
            ),
          ],
        );
      },
    );
  }
}

/// Circular profile avatar showing the user's photo or monogram initial.
class _SidebarUserAvatar extends StatelessWidget {
  /// Creates a sidebar avatar for [displayName] and optional [photoUrl].
  const _SidebarUserAvatar({required this.displayName, required this.photoUrl});

  /// Display name used to derive the fallback initial.
  final String displayName;

  /// Optional remote profile image URL.
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    if (url == null) {
      return _AvatarMonogram(displayName: displayName);
    }

    return ClipOval(
      child: Image.network(
        url,
        width: AppSize.smallThumbnailSize,
        height: AppSize.smallThumbnailSize,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _AvatarMonogram(displayName: displayName),
      ),
    );
  }
}

/// Circular monogram badge shown when no profile picture is available.
class _AvatarMonogram extends StatelessWidget {
  /// Creates a monogram badge derived from [displayName].
  const _AvatarMonogram({required this.displayName});

  /// Name whose first character is displayed inside the badge.
  final String displayName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final trimmed = displayName.trim();
    final initial = trimmed.isEmpty ? null : trimmed.substring(0, 1).toUpperCase();

    return SizedBox.square(
      dimension: AppSize.smallThumbnailSize,
      child: DecoratedBox(
        decoration: BoxDecoration(color: financial.positive, shape: BoxShape.circle),
        child: Center(
          child: initial != null
              ? Text(initial, style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onPrimary))
              : Icon(LucideIcons.user, size: AppSize.navIconSize, color: colors.onPrimary),
        ),
      ),
    );
  }
}
