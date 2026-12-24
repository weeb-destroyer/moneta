import 'package:flutter/material.dart';

import '../layout/layout.dart';

/// Subtle shadow opacity for the selected segmented tab pill.
const _activeTabShadowAlpha = 0.06;

/// Blur radius for the selected segmented tab pill shadow.
const _activeTabShadowBlurRadius = 4.0;

/// Vertical offset for the selected segmented tab pill shadow.
const _activeTabShadowOffsetY = 1.0;

/// Descriptor for a single selectable option inside [AppSegmentedTabBar].
class AppSegmentedTabItem<T> {
  /// Creates a segmented tab descriptor.
  const AppSegmentedTabItem({required this.value, required this.label, this.key});

  /// Value emitted when this tab is selected.
  final T value;

  /// Localized text displayed on the tab pill.
  final String label;

  /// Optional widget key attached to the tab pill for testing or identification.
  final Key? key;
}

/// Shared segmented pill tab bar used for filter and view-mode switches across screens.
class AppSegmentedTabBar<T> extends StatelessWidget {
  /// Creates a segmented pill tab bar.
  const AppSegmentedTabBar({
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.enabled = true,
    this.activeColor,
    super.key,
  });

  /// Ordered tab descriptors displayed inside the bar.
  final List<AppSegmentedTabItem<T>> items;

  /// Currently selected value.
  final T selectedValue;

  /// Callback invoked when the user taps an enabled tab.
  final ValueChanged<T> onSelected;

  /// Whether tabs accept tap interactions.
  final bool enabled;

  /// Optional accent color for the selected tab label (defaults to `colorScheme.primary`).
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(color: colors.surfaceContainer, borderRadius: AppCorner.navItem),
      child: Padding(
        padding: AppInsets.segmentedControl,
        child: Wrap(
          spacing: AppGapSize.textPair,
          runSpacing: AppGapSize.textPair,
          children: [
            for (final item in items)
              AppSegmentedTabPill(
                key: item.key,
                label: item.label,
                isSelected: item.value == selectedValue,
                activeColor: activeColor,
                onTap: enabled ? () => onSelected(item.value) : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// Shared visual pill button used inside [AppSegmentedTabBar].
class AppSegmentedTabPill extends StatelessWidget {
  /// Creates a segmented tab pill button.
  const AppSegmentedTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.activeColor,
    super.key,
  });

  /// Localized label displayed inside the pill.
  final String label;

  /// Whether this pill is currently active.
  final bool isSelected;

  /// Optional accent color for the selected label (defaults to `colorScheme.primary`).
  final Color? activeColor;

  /// Tap callback; pass `null` to disable interaction.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final resolvedActiveColor = activeColor ?? colors.primary;

    return DecoratedBox(
      decoration: isSelected
          ? BoxDecoration(
              color: colors.surfaceContainerLowest,
              borderRadius: AppCorner.compactControl,
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: _activeTabShadowAlpha),
                  blurRadius: _activeTabShadowBlurRadius,
                  offset: const Offset(0, _activeTabShadowOffsetY),
                ),
              ],
            )
          : const BoxDecoration(),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: AppCorner.compactControl,
        child: InkWell(
          borderRadius: AppCorner.compactControl,
          onTap: onTap,
          child: Padding(
            padding: AppInsets.segmentedTab,
            child: Text(
              label,
              style: isSelected
                  ? context.textTheme.labelMedium?.semiBold.copyWith(color: resolvedActiveColor)
                  : context.textTheme.labelMedium?.medium.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}
