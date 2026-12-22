import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../bloc/loans_bloc.dart';

/// Hairline border width for summary KPI cards.
const _hairlineWidth = 1.0;

/// Single-line cap for KPI labels and monetary values.
const _singleLine = 1;

/// Displays total receivable, total payable, and net balance KPIs across open debts.
class LoansSummaryStrip extends StatelessWidget {
  /// Creates the loans summary strip.
  const LoansSummaryStrip({required this.isCompact, super.key});

  /// Whether KPI cards stack vertically for compact viewports.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;

    return BlocSelector<
      LoansBloc,
      LoansState,
      ({String? currencyCode, int receivableMinor, int payableMinor, int netMinor, bool hasMixedCurrencies})
    >(
      selector: (state) => (
        currencyCode: state.summaryCurrencyCode,
        receivableMinor: state.totalReceivableMinor,
        payableMinor: state.totalPayableMinor,
        netMinor: state.netMinor,
        hasMixedCurrencies: state.hasMixedCurrencies,
      ),
      builder: (context, summary) {
        if (summary.hasMixedCurrencies || summary.currencyCode == null) {
          return Card(
            color: colors.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: AppCorner.panel,
              side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
            ),
            child: Padding(
              padding: AppInsets.kpiCard,
              child: Row(
                children: [
                  Icon(LucideIcons.info, size: AppSize.navIconSize, color: colors.onSurfaceVariant),
                  AppGaps.inlineControl,
                  Expanded(
                    child: Text(
                      l10n.loans_summary_mixedCurrencyNote,
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final currencyCode = summary.currencyCode!;
        final netColor = summary.netMinor > 0
            ? financial.positive
            : summary.netMinor < 0
            ? financial.negative
            : colors.onSurface;

        final receivableCard = _LoanMetricCard(
          label: l10n.loans_summary_receivable,
          value: formatMinorCurrency(summary.receivableMinor, currencyCode),
          valueColor: financial.positive,
          icon: LucideIcons.handCoins,
          iconBackground: financial.positiveContainer,
          iconColor: financial.onPositiveContainer,
        );
        final payableCard = _LoanMetricCard(
          label: l10n.loans_summary_payable,
          value: formatMinorCurrency(summary.payableMinor, currencyCode),
          valueColor: financial.negative,
          icon: LucideIcons.landmark,
          iconBackground: financial.negativeContainer,
          iconColor: financial.onNegativeContainer,
        );
        final netCard = _LoanMetricCard(
          label: l10n.loans_summary_net,
          value: formatMinorCurrency(summary.netMinor, currencyCode),
          valueColor: netColor,
          icon: LucideIcons.scale,
          iconBackground: colors.tertiaryContainer,
          iconColor: colors.onTertiaryContainer,
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [receivableCard, AppGaps.formField, payableCard, AppGaps.formField, netCard],
          );
        }

        return Row(
          children: [
            Expanded(child: receivableCard),
            AppGaps.inlineGroup,
            Expanded(child: payableCard),
            AppGaps.inlineGroup,
            Expanded(child: netCard),
          ],
        );
      },
    );
  }
}

/// Compact KPI card displaying a single open-debt aggregate.
class _LoanMetricCard extends StatelessWidget {
  /// Creates a loan metric card.
  const _LoanMetricCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
  });

  /// Localized metric label.
  final String label;

  /// Formatted monetary total.
  final String value;

  /// Semantic foreground color for [value].
  final Color valueColor;

  /// Leading icon.
  final IconData icon;

  /// Badge container background color.
  final Color iconBackground;

  /// Badge icon foreground color.
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Card(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: AppCorner.panel,
        side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
      ),
      child: Padding(
        padding: AppInsets.kpiCard,
        child: Row(
          children: [
            SizedBox.square(
              dimension: AppSize.smallThumbnailSize,
              child: DecoratedBox(
                decoration: BoxDecoration(color: iconBackground, borderRadius: AppCorner.badge),
                child: Icon(icon, size: AppSize.navIconSize, color: iconColor),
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
                    style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  AppGaps.textPair,
                  Text(
                    value,
                    maxLines: _singleLine,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.semiBold.copyWith(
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
