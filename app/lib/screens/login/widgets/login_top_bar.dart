import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/settings/settings.dart';
import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import 'login_brand_badge.dart';

/// Hairline thickness for the bottom divider separating the header from content.
const _dividerThickness = 1.0;

/// Maximum fraction of top bar width allocated to the language selector button.
const _languageSelectorMaxWidthFraction = 0.5;

/// Top bar displayed across the login screen with brand wordmark and preferences.
class LoginTopBar extends StatelessWidget {
  /// Creates the login top bar.
  const LoginTopBar({required this.isWideLayout, super.key});

  /// Whether the surrounding viewport uses the wide split-screen layout.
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
                        child: const _LanguageSelectorButton(),
                      ),
                      AppGaps.inlineItems,
                      const _ThemeToggleButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Divider(height: _dividerThickness, thickness: _dividerThickness, color: colors.outlineVariant),
        ],
      ),
    );
  }
}

/// Outlined dropdown-style button displaying the active language preference.
class _LanguageSelectorButton extends StatelessWidget {
  /// Creates the login header language selector.
  const _LanguageSelectorButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return BlocSelector<SettingsBloc, SettingsState, (Language, bool)>(
      selector: (state) => (state.language, state.isLoading || state.isInitial),
      builder: (context, selection) {
        final (language, busy) = selection;
        return OutlinedButton(
          key: Key(AppKeys.login.languageSelector),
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

/// Outlined icon button that toggles between light and dark interface themes.
class _ThemeToggleButton extends StatelessWidget {
  /// Creates the login header appearance toggle.
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final visualHeight = AppSize.buttonHeight + Theme.of(context).visualDensity.baseSizeAdjustment.dy;
    return BlocSelector<SettingsBloc, SettingsState, bool>(
      selector: (state) => state.isLoading || state.isInitial,
      builder: (context, busy) {
        return IconButton.outlined(
          key: Key(AppKeys.login.themeToggle),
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
