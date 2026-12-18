import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';

/// Maximum content width for the product overview column.
const loginShowcaseMaxWidth = 520.0;

/// Tight line height for the display hero headline.
const _heroLineHeight = 1.15;

/// Proportional flex weights matching the 51% / 25% / 24% preview breakdown.
const _checkingShareFlex = 51;
const _spendingShareFlex = 25;
const _travelShareFlex = 24;

/// Alpha for subtle horizontal dividers inside preview and feature lists.
const _subtleDividerAlpha = 0.55;

/// Icon size inside each feature highlight badge.
const _featureIconSize = 20.0;

/// Hairline border width for the preview card container.
const _cardBorderWidth = 1.0;

/// Product showcase column displayed on the left side of the login screen.
class LoginShowcasePanel extends StatelessWidget {
  /// Creates the login showcase panel.
  const LoginShowcasePanel({required this.isWideLayout, super.key});

  /// Whether the panel is rendered inside the desktop split-screen layout.
  final bool isWideLayout;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final heroStyle = (isWideLayout ? context.textTheme.displaySmall : context.textTheme.headlineMedium)?.bold.copyWith(
      color: colors.onSurface,
      height: _heroLineHeight,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: loginShowcaseMaxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.login_heroTitle, style: heroStyle),
          AppGaps.contentBlock,
          Text(l10n.login_heroSubtitle, style: context.textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant)),
          AppGaps.majorSections,
          _NetWorthPreviewCard(compact: !isWideLayout),
          AppGaps.majorSections,
          _FeatureHighlightRow(
            icon: LucideIcons.bookOpen,
            title: l10n.login_feature_multiLedgerTitle,
            description: l10n.login_feature_multiLedgerDescription,
          ),
          const _SubtleDivider(),
          _FeatureHighlightRow(
            icon: LucideIcons.chartPie,
            title: l10n.login_feature_budgetsTitle,
            description: l10n.login_feature_budgetsDescription,
          ),
          const _SubtleDivider(),
          _FeatureHighlightRow(
            icon: LucideIcons.landmark,
            title: l10n.login_feature_loansTitle,
            description: l10n.login_feature_loansDescription,
          ),
        ],
      ),
    );
  }
}

/// Workspace footer caption rendered below the showcase content.
class LoginWorkspaceFooter extends StatelessWidget {
  /// Creates the muted footer caption.
  const LoginWorkspaceFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: loginShowcaseMaxWidth),
      child: Text(
        context.l10n.login_footerWorkspace,
        style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// Illustrative multi-currency net worth card previewing Moneta's workspace.
class _NetWorthPreviewCard extends StatelessWidget {
  /// Creates the preview card.
  const _NetWorthPreviewCard({required this.compact});

  /// Whether tighter internal padding should be used for compact viewports.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financialColors = _resolveFinancialColors(context);
    final l10n = context.l10n;
    final cardPadding = compact ? AppInsets.card : AppInsets.featureCard;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppCorner.panel,
        border: Border.all(color: colors.outlineVariant, width: _cardBorderWidth),
      ),
      child: Padding(
        padding: cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.start,
              spacing: AppGapSize.contentGroup,
              runSpacing: AppGapSize.inlineItems,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.login_preview_netWorthLabel,
                      style: context.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    AppGaps.textPair,
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.login_preview_netWorthValue,
                        style: context.textTheme.headlineMedium?.semiBold.mono.copyWith(color: colors.onSurface),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.login_preview_incomeDelta,
                      style: context.textTheme.labelMedium?.semiBold.mono.copyWith(color: financialColors.positive),
                    ),
                    AppGaps.textPair,
                    Text(
                      l10n.login_preview_expenseDelta,
                      style: context.textTheme.labelMedium?.mono.copyWith(color: financialColors.negative),
                    ),
                  ],
                ),
              ],
            ),
            AppGaps.sections,
            const _AllocationBar(),
            AppGaps.sections,
            _AccountBreakdownRow(
              label: l10n.login_preview_checkingAccount,
              share: l10n.login_preview_checkingShare,
              amount: l10n.login_preview_checkingAmount,
            ),
            const _SubtleDivider(padding: AppInsets.compactDivider),
            _AccountBreakdownRow(
              label: l10n.login_preview_spendingAccount,
              share: l10n.login_preview_spendingShare,
              amount: l10n.login_preview_spendingAmount,
            ),
            const _SubtleDivider(padding: AppInsets.compactDivider),
            _AccountBreakdownRow(
              label: l10n.login_preview_travelAccount,
              share: l10n.login_preview_travelShare,
              amount: l10n.login_preview_travelAmount,
            ),
          ],
        ),
      ),
    );
  }
}

/// Proportional three-segment currency allocation bar.
class _AllocationBar extends StatelessWidget {
  /// Creates the allocation bar.
  const _AllocationBar();

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financialColors = _resolveFinancialColors(context);

    return ExcludeSemantics(
      child: SizedBox(
        height: AppSize.linearIndicatorHeight,
        child: Row(
          children: [
            Expanded(
              flex: _checkingShareFlex,
              child: DecoratedBox(
                decoration: BoxDecoration(color: colors.primary, borderRadius: AppCorner.indicator),
                child: const SizedBox.expand(),
              ),
            ),
            AppGaps.tightInlineItems,
            Expanded(
              flex: _spendingShareFlex,
              child: DecoratedBox(
                decoration: BoxDecoration(color: financialColors.positive, borderRadius: AppCorner.indicator),
                child: const SizedBox.expand(),
              ),
            ),
            AppGaps.tightInlineItems,
            Expanded(
              flex: _travelShareFlex,
              child: DecoratedBox(
                decoration: BoxDecoration(color: financialColors.warning, borderRadius: AppCorner.indicator),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single currency account row inside the net worth preview card.
class _AccountBreakdownRow extends StatelessWidget {
  /// Creates an account breakdown row.
  const _AccountBreakdownRow({required this.label, required this.share, required this.amount});

  /// Account currency and purpose label.
  final String label;

  /// Percentage share of total net worth.
  final String share;

  /// Formatted currency balance.
  final String amount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppGapSize.inlineItems,
      runSpacing: AppGapSize.textPair,
      children: [
        Text(label, style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurface)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(share, style: context.textTheme.bodySmall?.mono.copyWith(color: colors.onSurfaceVariant)),
            AppGaps.inlineGroup,
            Flexible(
              child: Text(amount, style: context.textTheme.bodyMedium?.semiBold.mono.copyWith(color: colors.onSurface)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Single feature highlight item with an icon badge, title, and description.
class _FeatureHighlightRow extends StatelessWidget {
  /// Creates a feature highlight row.
  const _FeatureHighlightRow({required this.icon, required this.title, required this.description});

  /// Lucide glyph illustrating the feature.
  final IconData icon;

  /// Short localized feature heading.
  final String title;

  /// Supporting localized feature summary.
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.square(
          dimension: AppSize.smallThumbnailSize,
          child: DecoratedBox(
            decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: AppCorner.badge),
            child: Center(
              child: Icon(icon, size: _featureIconSize, color: colors.primary),
            ),
          ),
        ),
        AppGaps.mediaContent,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: context.textTheme.titleSmall?.bold.copyWith(color: colors.onSurface)),
              AppGaps.textPair,
              Text(description, style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Hairline horizontal divider with semantic vertical padding.
class _SubtleDivider extends StatelessWidget {
  /// Creates a subtle divider wrapped in [padding].
  const _SubtleDivider({this.padding = AppInsets.sectionDivider});

  /// Semantic padding applied around the divider line.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Divider(color: context.colorScheme.outlineVariant.withValues(alpha: _subtleDividerAlpha)),
    );
  }
}

/// Resolves [FinancialColors] from the active theme, falling back by brightness in unconfigured hosts.
FinancialColors _resolveFinancialColors(BuildContext context) {
  return Theme.of(context).extension<FinancialColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? FinancialColors.dark : FinancialColors.light);
}
