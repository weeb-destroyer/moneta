import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';

/// Hairline border width for summary metric cards.
const _hairlineWidth = 1.0;

/// Single-line cap for metric labels and counts.
const _singleLine = 1;

/// Summary KPI strip displaying overdue, upcoming-soon (7 days), and total pending reminder counts.
class RemindersSummaryStrip extends StatelessWidget {
  /// Creates the reminders summary strip.
  const RemindersSummaryStrip({
    required this.overdueCount,
    required this.upcomingSoonCount,
    required this.pendingCount,
    required this.isCompact,
    super.key,
  });

  /// Number of pending reminders past their scheduled date.
  final int overdueCount;

  /// Number of pending reminders due today or within the next 7 days.
  final int upcomingSoonCount;

  /// Total number of pending reminders.
  final int pendingCount;

  /// Whether the viewport uses a compact stacked layout.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;

    final overdueCard = _SummaryMetricCard(
      icon: LucideIcons.circleAlert,
      iconBg: overdueCount > 0 ? financial.negativeContainer : colors.surfaceContainerHighest,
      iconFg: overdueCount > 0 ? financial.onNegativeContainer : colors.onSurfaceVariant,
      label: l10n.reminders_summary_overdue,
      value: '$overdueCount',
      valueColor: overdueCount > 0 ? financial.negative : colors.onSurface,
    );
    final upcomingSoonCard = _SummaryMetricCard(
      icon: LucideIcons.clock,
      iconBg: upcomingSoonCount > 0 ? financial.warningContainer : colors.surfaceContainerHighest,
      iconFg: upcomingSoonCount > 0 ? financial.onWarningContainer : colors.onSurfaceVariant,
      label: l10n.reminders_summary_upcomingSoon,
      value: '$upcomingSoonCount',
      valueColor: upcomingSoonCount > 0 ? financial.warning : colors.onSurface,
    );
    final pendingCard = _SummaryMetricCard(
      icon: LucideIcons.bellRing,
      iconBg: colors.primaryContainer,
      iconFg: colors.onPrimaryContainer,
      label: l10n.reminders_summary_pending,
      value: '$pendingCount',
      valueColor: colors.onSurface,
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [overdueCard, AppGaps.items, upcomingSoonCard, AppGaps.items, pendingCard],
      );
    }

    return Row(
      children: [
        Expanded(child: overdueCard),
        AppGaps.inlineControl,
        Expanded(child: upcomingSoonCard),
        AppGaps.inlineControl,
        Expanded(child: pendingCard),
      ],
    );
  }
}

/// Single KPI card inside [RemindersSummaryStrip].
class _SummaryMetricCard extends StatelessWidget {
  /// Creates a summary metric card.
  const _SummaryMetricCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  /// Leading icon displayed in the badge.
  final IconData icon;

  /// Background color of the icon badge.
  final Color iconBg;

  /// Foreground color of the icon badge.
  final Color iconFg;

  /// Localized metric label.
  final String label;

  /// Formatted metric count.
  final String value;

  /// Semantic foreground color for [value].
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: AppCorner.panel,
        border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.card,
        child: Row(
          children: [
            SizedBox.square(
              dimension: AppSize.smallThumbnailSize,
              child: DecoratedBox(
                decoration: BoxDecoration(color: iconBg, borderRadius: AppCorner.badge),
                child: Icon(icon, size: AppSize.navIconSize, color: iconFg),
              ),
            ),
            AppGaps.inlineControl,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: _singleLine,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  AppGaps.textPair,
                  Text(
                    value,
                    maxLines: _singleLine,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleLarge?.bold.copyWith(
                      color: valueColor,
                      fontFamily: AppFontFamily.mono,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
