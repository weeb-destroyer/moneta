import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';

/// Hairline thickness for card borders.
const _hairlineWidth = 1.0;

/// Reusable card container for a management section on the workspace settings screen.
class SettingsSectionCard extends StatelessWidget {
  /// Creates a settings section card with a header badge, title, subtitle, and header CTA.
  const SettingsSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionKey,
    required this.child,
    this.onActionPressed,
    this.isActionLoading = false,
    super.key,
  });

  /// Leading icon displayed inside the tinted header badge.
  final IconData icon;

  /// Localized section heading.
  final String title;

  /// Localized section description.
  final String subtitle;

  /// Localized label for the header action button.
  final String actionLabel;

  /// Stable key for the header action button.
  final Key actionKey;

  /// Callback invoked when the header action button is pressed; `null` disables it.
  final VoidCallback? onActionPressed;

  /// Whether the header action button displays a loading state.
  final bool isActionLoading;

  /// Body content rendered beneath the section header.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppCorner.panel,
        border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.featureCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SectionHeader(
              icon: icon,
              title: title,
              subtitle: subtitle,
              actionLabel: actionLabel,
              actionKey: actionKey,
              onActionPressed: onActionPressed,
              isActionLoading: isActionLoading,
            ),
            AppGaps.contentBlock,
            child,
          ],
        ),
      ),
    );
  }
}

/// Adaptive header pairing the icon badge and title block with an action CTA.
class _SectionHeader extends StatelessWidget {
  /// Creates the section card header.
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionKey,
    this.onActionPressed,
    this.isActionLoading = false,
  });

  /// Leading icon displayed inside the badge.
  final IconData icon;

  /// Section title.
  final String title;

  /// Section description.
  final String subtitle;

  /// Label for the action button.
  final String actionLabel;

  /// Key identifying the action button.
  final Key actionKey;

  /// Callback invoked when the action button is pressed; `null` disables it.
  final VoidCallback? onActionPressed;

  /// Whether the action button displays a loading state.
  final bool isActionLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    final titleBlock = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.square(
          dimension: AppSize.smallThumbnailSize,
          child: DecoratedBox(
            decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: AppCorner.badge),
            child: Icon(icon, size: AppSize.navIconSize, color: colors.primary),
          ),
        ),
        AppGaps.inlineControl,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: context.textTheme.titleMedium?.bold.copyWith(color: colors.onSurface)),
              AppGaps.textPair,
              Text(subtitle, style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );

    final actionButton = AppButton(
      key: actionKey,
      size: AppButtonSize.small,
      icon: const Icon(LucideIcons.plus, size: AppSize.smallIconSize),
      label: actionLabel,
      isLoading: isActionLoading,
      onPressed: onActionPressed,
    );

    return AppAdaptiveLayout.builder(
      builder: (context, windowSize) {
        if (windowSize.isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [titleBlock, AppGaps.formField, actionButton],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleBlock),
            AppGaps.inlineGroup,
            actionButton,
          ],
        );
      },
    );
  }
}
