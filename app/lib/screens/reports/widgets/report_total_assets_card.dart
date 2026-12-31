import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../../../widgets/widgets.dart';
import '../bloc/reports_bloc.dart';
import '../models/models.dart';

/// Hairline border width for the summary card.
const _hairlineWidth = 1.0;

/// Single-line cap for card headings and formatted amounts.
const _singleLine = 1;

/// Threshold separating negative, zero, and positive minor-unit amounts.
const _zeroMinor = 0;

/// Separator placed between inline metadata items.
const _metadataSeparator = '·';

/// Prominent summary card displaying total opening assets, total closing assets, and net change for included wallets.
class ReportTotalAssetsCard extends StatelessWidget {
  /// Creates the total assets summary card.
  const ReportTotalAssetsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return BlocSelector<
      ReportsBloc,
      ReportsState,
      ({
        List<CurrencyAssetSummary> summaries,
        int includedCount,
        int excludedCount,
        bool hasCustomSelection,
        bool isLoading,
      })
    >(
      selector: (state) => (
        summaries: state.totalAssetsByCurrency,
        includedCount: state.includedWalletCount,
        excludedCount: state.excludedWalletCount,
        hasCustomSelection: state.hasCustomWalletSelection,
        isLoading: state.isLoading,
      ),
      builder: (context, view) {
        return Card(
          key: Key(AppKeys.reports.totalAssetsCard),
          color: colors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: AppCorner.panel,
            side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
          ),
          child: Padding(
            padding: AppInsets.featureCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox.square(
                      dimension: AppSize.smallThumbnailSize,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: AppCorner.badge),
                        child: Icon(LucideIcons.wallet, size: AppSize.navIconSize, color: colors.onPrimaryContainer),
                      ),
                    ),
                    AppGaps.inlineControl,
                    Expanded(
                      child: Text(
                        l10n.reports_totalAssetsTitle,
                        maxLines: _singleLine,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                      ),
                    ),
                    if (view.isLoading) const AppProgressIndicator(),
                  ],
                ),
                AppGaps.contentBlock,
                if (view.summaries.isEmpty)
                  Text(
                    l10n.reports_noIncludedWallets,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var index = 0; index < view.summaries.length; index++) ...[
                        _CurrencyAssetSummaryBlock(
                          summary: view.summaries[index],
                          showCurrencyHeader: view.summaries.length > 1,
                        ),
                        if (index < view.summaries.length - 1)
                          Padding(
                            padding: AppInsets.sectionDivider,
                            child: Divider(
                              height: _hairlineWidth,
                              thickness: _hairlineWidth,
                              color: colors.outlineVariant,
                            ),
                          ),
                      ],
                    ],
                  ),
                AppGaps.contentBlock,
                Wrap(
                  spacing: AppGapSize.inlineItems,
                  runSpacing: AppGapSize.inlineItems,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.reports_includedWalletCount(view.includedCount),
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    if (view.excludedCount > _zeroMinor) ...[
                      Text(_metadataSeparator, style: context.textTheme.bodySmall?.copyWith(color: colors.outline)),
                      Text(
                        l10n.reports_excludedWalletCount(view.excludedCount),
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                    if (view.hasCustomSelection) ...[
                      AppGaps.inlineItems,
                      AppButton(
                        key: Key(AppKeys.reports.resetWalletSelectionButton),
                        variant: AppButtonVariant.tertiary,
                        size: AppButtonSize.small,
                        label: l10n.reports_resetDefaults,
                        onPressed: () => context.read<ReportsBloc>().add(const ReportsEvent.walletInclusionReset()),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Displays closing total assets alongside opening total and net change for a single currency.
class _CurrencyAssetSummaryBlock extends StatelessWidget {
  /// Creates a currency asset summary block.
  const _CurrencyAssetSummaryBlock({required this.summary, required this.showCurrencyHeader});

  /// Aggregated opening, closing, and net totals for one currency.
  final CurrencyAssetSummary summary;

  /// Whether to render the ISO currency code label above the hero amount (used when multiple currencies exist).
  final bool showCurrencyHeader;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;

    final closingColor = summary.closingTotalMinor < _zeroMinor ? financial.negative : colors.onSurface;
    final changeColor = summary.netChangeMinor > _zeroMinor
        ? financial.positive
        : summary.netChangeMinor < _zeroMinor
        ? financial.negative
        : colors.onSurfaceVariant;
    final changePrefix = summary.netChangeMinor > _zeroMinor ? '+' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showCurrencyHeader) ...[
          Text(
            summary.currencyCode,
            style: context.textTheme.labelMedium?.semiBold.copyWith(color: colors.onSurfaceVariant),
          ),
          AppGaps.textPair,
        ],
        Text(
          formatMinorCurrency(summary.closingTotalMinor, summary.currencyCode),
          style: context.textTheme.headlineMedium?.bold.mono.copyWith(color: closingColor),
        ),
        AppGaps.formField,
        Wrap(
          spacing: AppGapSize.sectionGrid,
          runSpacing: AppGapSize.formField,
          children: [
            _AssetMetricItem(
              label: l10n.reports_openingBalance,
              value: formatMinorCurrency(summary.openingTotalMinor, summary.currencyCode),
              valueColor: summary.openingTotalMinor < _zeroMinor ? financial.negative : colors.onSurface,
            ),
            _AssetMetricItem(
              label: l10n.reports_closingBalance,
              value: formatMinorCurrency(summary.closingTotalMinor, summary.currencyCode),
              valueColor: closingColor,
            ),
            _AssetMetricItem(
              label: l10n.reports_netChange,
              value: '$changePrefix${formatMinorCurrency(summary.netChangeMinor, summary.currencyCode)}',
              valueColor: changeColor,
            ),
          ],
        ),
      ],
    );
  }
}

/// Compact labeled monetary metric displayed inside [_CurrencyAssetSummaryBlock].
class _AssetMetricItem extends StatelessWidget {
  /// Creates a labeled metric item.
  const _AssetMetricItem({required this.label, required this.value, required this.valueColor});

  /// Metric label.
  final String label;

  /// Formatted monetary value.
  final String value;

  /// Foreground color applied to [value].
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
        AppGaps.textPair,
        Text(value, style: context.textTheme.titleSmall?.semiBold.mono.copyWith(color: valueColor)),
      ],
    );
  }
}
