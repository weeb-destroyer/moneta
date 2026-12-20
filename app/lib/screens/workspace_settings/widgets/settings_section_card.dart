import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';

/// Hairline thickness for card borders.
const _hairlineWidth = 1.0;

/// Reusable card container for a management section on the workspace settings screen.
class SettingsSectionCard extends StatelessWidget {
  /// Creates a settings section card with a header badge, title, subtitle, and read-only CTA.
  const SettingsSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionKey,
    required this.child,
    super.key,
  });

  /// Leading icon displayed inside the tinted header badge.
  final IconData icon;

  /// Localized section heading.
  final String title;

  /// Localized section description.
  final String subtitle;

  /// Localized label for the disabled header action button.
  final String actionLabel;

  /// Stable key for the disabled header action button.
  final Key actionKey;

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
            ),
            AppGaps.contentBlock,
            child,
          ],
        ),
      ),
    );
  }
}

/// Adaptive header pairing the icon badge and title block with a disabled action CTA.
class _SectionHeader extends StatelessWidget {
  /// Creates the section card header.
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionKey,
  });

  /// Leading icon displayed inside the badge.
  final IconData icon;

  /// Section title.
  final String title;

  /// Section description.
  final String subtitle;

  /// Label for the non-interactive action button.
  final String actionLabel;

  /// Key identifying the action button.
  final Key actionKey;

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
      onPressed: null,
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
