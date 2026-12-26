import 'dart:math' as math;

import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../../../widgets/widgets.dart';
import '../../ledger/bloc/ledger_bloc.dart';
import '../../ledger/models/models.dart';
import '../models/models.dart';

/// Hairline thickness for card borders and horizontal chart gridlines.
const _hairlineWidth = 1.0;

/// Single-line cap for chart titles, month labels, and compact values.
const _singleLine = 1;

/// Fixed plot area height for vertical income/expense bars.
const _chartPlotHeight = 180.0;

/// Maximum pixel width of each individual income or expense bar.
const _maxBarWidth = 18.0;

/// Minimum visible pixel height for a non-zero bar so tiny values remain perceptible.
const _minBarHeight = 3.0;

/// Corner radius applied to the top edge of vertical bars.
const _barTopRadius = 4.0;

/// Gap between paired income and expense bars within the same month.
const _barPairGap = 4.0;

/// Diameter of each legend color dot.
const _legendDotSize = 10.0;

/// Background opacity applied to the selected month column.
const _selectedColumnAlpha = 0.45;

/// Half-scale factor used for the mid-height gridline label.
const _halfScale = 2;

/// Width reserved for compact Y-axis tick labels.
const _yAxisWidth = 56.0;

/// Vertical gap separating month labels beneath the plot baseline.
const _xLabelHeight = 28.0;

/// Divisor converting raw units into thousands (`K`).
const _thousandDivisor = 1000.0;

/// Divisor converting raw units into millions (`M`).
const _millionDivisor = 1000000.0;

/// Divisor converting raw units into billions (`B`).
const _billionDivisor = 1000000000.0;

/// Dashboard card rendering a vertical paired bar chart comparing monthly income and expense over the last 6 months.
class MonthlyCashFlowBarCard extends StatefulWidget {
  /// Creates the 6-month income vs. expense bar chart card.
  const MonthlyCashFlowBarCard({super.key});

  @override
  State<MonthlyCashFlowBarCard> createState() => _MonthlyCashFlowBarCardState();
}

/// State tracking which month column is currently selected for detailed inspection.
class _MonthlyCashFlowBarCardState extends State<MonthlyCashFlowBarCard> {
  /// Selected month column, or `null` when defaulting to the latest month.
  LedgerMonth? _selectedMonth;

  /// Selects or toggles [month].
  void _toggleMonth(LedgerMonth month) {
    setState(() {
      _selectedMonth = _selectedMonth == month ? null : month;
    });
  }

  /// Formats [minorAmount] compactly (e.g. `5M`, `250K`, `1.2B`) for Y-axis grid labels.
  String _formatCompactAxis(int minorAmount, String currencyCode) {
    if (minorAmount == 0) return '0';
    final decimals = currencyDecimalDigits(currencyCode);
    final major = decimals == 0 ? minorAmount.toDouble() : minorAmount / math.pow(10, decimals);
    if (major >= _billionDivisor) {
      return '${_trimTrailingZero(major / _billionDivisor)}B';
    }
    if (major >= _millionDivisor) {
      return '${_trimTrailingZero(major / _millionDivisor)}M';
    }
    if (major >= _thousandDivisor) {
      return '${_trimTrailingZero(major / _thousandDivisor)}K';
    }
    return major.toStringAsFixed(0);
  }

  /// Formats [value] with one decimal digit when fractional, otherwise as a whole integer.
  String _trimTrailingZero(double value) {
    final rounded = value.toStringAsFixed(1);
    return rounded.endsWith('.0') ? rounded.substring(0, rounded.length - 2) : rounded;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;
    final localeName = Localizations.localeOf(context).toString();

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({
        List<Transaction> recentTransactions,
        TransactionDateBasis dateBasis,
        String? summaryCurrencyCode,
        bool isLoading,
      })
    >(
      selector: (state) => (
        recentTransactions: state.recentTransactions,
        dateBasis: state.dateBasis,
        summaryCurrencyCode: state.allLedgersSummaryCurrencyCode,
        isLoading: state.isLoadingRecentTransactions,
      ),
      builder: (context, view) {
        final currencyCode = view.summaryCurrencyCode;
        final summary = currencyCode == null
            ? MonthlyCashFlowSummary.empty
            : MonthlyCashFlowSummary.lastSixMonths(
                endMonth: LedgerMonth.current(),
                transactions: view.recentTransactions,
                dateBasis: view.dateBasis,
              );

        MonthlyCashFlowBar? selectedBar;
        if (summary.bars.isNotEmpty) {
          final targetMonth = _selectedMonth ?? summary.bars.last.month;
          for (final bar in summary.bars) {
            if (bar.month == targetMonth) {
              selectedBar = bar;
              break;
            }
          }
        }

        return Card(
          key: Key(AppKeys.home.overviewCashFlowChartCard),
          color: colors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: AppCorner.panel,
            side: BorderSide(color: colors.outlineVariant, width: _hairlineWidth),
          ),
          child: Padding(
            padding: AppInsets.featureCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox.square(
                      dimension: AppSize.smallThumbnailSize,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: AppCorner.badge),
                        child: Icon(
                          LucideIcons.chartColumn,
                          size: AppSize.navIconSize,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    AppGaps.inlineControl,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.home_overview_cashFlowChartTitle,
                            maxLines: _singleLine,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                          ),
                          Text(
                            l10n.home_overview_cashFlowChartSubtitle,
                            maxLines: _singleLine,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    if (view.isLoading) const AppProgressIndicator(),
                  ],
                ),
                AppGaps.contentBlock,
                if (currencyCode == null)
                  Text(
                    l10n.home_overview_cashFlowChartMixedCurrency,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  )
                else if (summary.maxAmountMinor == 0)
                  Text(
                    l10n.home_overview_cashFlowChartEmpty,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  )
                else ...[
                  Wrap(
                    spacing: AppGapSize.contentGroup,
                    runSpacing: AppGapSize.textPair,
                    children: [
                      _SeriesLegendItem(color: financial.positive, label: l10n.home_overview_cashFlowChartIncome),
                      _SeriesLegendItem(color: financial.negative, label: l10n.home_overview_cashFlowChartExpense),
                    ],
                  ),
                  AppGaps.contentBlock,
                  SizedBox(
                    height: _chartPlotHeight + _xLabelHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: _yAxisWidth,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _formatCompactAxis(summary.maxAmountMinor, currencyCode),
                                maxLines: _singleLine,
                                style: context.textTheme.labelSmall?.mono.copyWith(color: colors.onSurfaceVariant),
                              ),
                              Text(
                                _formatCompactAxis(summary.maxAmountMinor ~/ _halfScale, currencyCode),
                                maxLines: _singleLine,
                                style: context.textTheme.labelSmall?.mono.copyWith(color: colors.onSurfaceVariant),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: _xLabelHeight),
                                child: Text(
                                  '0',
                                  maxLines: _singleLine,
                                  style: context.textTheme.labelSmall?.mono.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppGaps.inlineItems,
                        Expanded(
                          child: Stack(
                            children: [
                              Positioned.fill(
                                bottom: _xLabelHeight,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Divider(
                                      height: _hairlineWidth,
                                      thickness: _hairlineWidth,
                                      color: colors.outlineVariant,
                                    ),
                                    Divider(
                                      height: _hairlineWidth,
                                      thickness: _hairlineWidth,
                                      color: colors.outlineVariant,
                                    ),
                                    Divider(
                                      height: _hairlineWidth,
                                      thickness: _hairlineWidth,
                                      color: colors.outlineVariant,
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final bar in summary.bars)
                                    Expanded(
                                      child: _MonthBarColumn(
                                        bar: bar,
                                        maxAmountMinor: summary.maxAmountMinor,
                                        label: DateFormat.MMM(localeName).format(DateTime(bar.month.year, bar.month.month)),
                                        incomeColor: financial.positive,
                                        expenseColor: financial.negative,
                                        isSelected: selectedBar?.month == bar.month,
                                        onTap: () => _toggleMonth(bar.month),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selectedBar != null) ...[
                    AppGaps.contentBlock,
                    Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    AppGaps.formField,
                    _SelectedMonthSummary(
                      monthLabel: DateFormat.yMMMM(localeName).format(DateTime(selectedBar.month.year, selectedBar.month.month)),
                      bar: selectedBar,
                      currencyCode: currencyCode,
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Compact color dot and label identifying the income or expense bar series.
class _SeriesLegendItem extends StatelessWidget {
  /// Creates a series legend item.
  const _SeriesLegendItem({required this.color, required this.label});

  /// Color swatch matching the bar series.
  final Color color;

  /// Localized series name.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: _legendDotSize,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        AppGaps.inlineItems,
        Text(label, style: context.textTheme.labelMedium?.medium.copyWith(color: context.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

/// Single month column containing paired income and expense vertical bars plus its month label.
class _MonthBarColumn extends StatelessWidget {
  /// Creates a month bar column for [bar].
  const _MonthBarColumn({
    required this.bar,
    required this.maxAmountMinor,
    required this.label,
    required this.incomeColor,
    required this.expenseColor,
    required this.isSelected,
    required this.onTap,
  });

  /// Income and expense totals for this month.
  final MonthlyCashFlowBar bar;

  /// Maximum value across the 6-month chart used to compute bar heights.
  final int maxAmountMinor;

  /// Short localized month label rendered beneath the baseline.
  final String label;

  /// Color of the income bar.
  final Color incomeColor;

  /// Color of the expense bar.
  final Color expenseColor;

  /// Whether this month column is highlighted.
  final bool isSelected;

  /// Callback invoked when the user taps this month column.
  final VoidCallback onTap;

  /// Scales [amountMinor] into a bar height within `[0, _chartPlotHeight]`.
  double _heightFor(int amountMinor) {
    if (amountMinor <= 0 || maxAmountMinor <= 0) return 0;
    final ratio = amountMinor / maxAmountMinor;
    return math.max(_minBarHeight, ratio * _chartPlotHeight);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final incomeHeight = _heightFor(bar.incomeMinor);
    final expenseHeight = _heightFor(bar.expenseMinor);

    return InkWell(
      onTap: onTap,
      borderRadius: AppCorner.compactControl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isSelected ? colors.primaryContainer.withValues(alpha: _selectedColumnAlpha) : null,
          borderRadius: AppCorner.compactControl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _barPairGap),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: _VerticalBarSegment(height: incomeHeight, color: incomeColor),
                      ),
                      const SizedBox(width: _barPairGap),
                      Flexible(
                        child: _VerticalBarSegment(height: expenseHeight, color: expenseColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: _xLabelHeight,
              child: Center(
                child: Text(
                  label,
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: isSelected ? colors.primary : colors.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single vertical bar rectangle with rounded top corners.
class _VerticalBarSegment extends StatelessWidget {
  /// Creates a vertical bar segment.
  const _VerticalBarSegment({required this.height, required this.color});

  /// Rendered height in logical pixels.
  final double height;

  /// Fill color of the bar.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxBarWidth),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(_barTopRadius)),
          ),
        ),
      ),
    );
  }
}

/// Summary strip showing exact income, expense, and net figures for the selected month.
class _SelectedMonthSummary extends StatelessWidget {
  /// Creates a summary strip for [bar].
  const _SelectedMonthSummary({required this.monthLabel, required this.bar, required this.currencyCode});

  /// Full localized month name (e.g. `December 2026`).
  final String monthLabel;

  /// Monthly cash-flow values to display.
  final MonthlyCashFlowBar bar;

  /// Currency code used to format monetary amounts.
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final l10n = context.l10n;
    final netColor = bar.netMinor < 0 ? financial.negative : financial.positive;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppGapSize.sectionGrid,
      runSpacing: AppGapSize.inlineItems,
      children: [
        Text(monthLabel, style: context.textTheme.labelLarge?.semiBold.copyWith(color: colors.onSurface)),
        Wrap(
          spacing: AppGapSize.contentGroup,
          runSpacing: AppGapSize.inlineItems,
          children: [
            _MetricValue(
              label: l10n.home_overview_cashFlowChartIncome,
              value: formatMinorCurrency(bar.incomeMinor, currencyCode),
              color: financial.positive,
            ),
            _MetricValue(
              label: l10n.home_overview_cashFlowChartExpense,
              value: formatMinorCurrency(bar.expenseMinor, currencyCode),
              color: financial.negative,
            ),
            _MetricValue(
              label: l10n.home_overview_cashFlowChartNet,
              value: formatMinorCurrency(bar.netMinor, currencyCode),
              color: netColor,
            ),
          ],
        ),
      ],
    );
  }
}

/// Single labeled monetary metric displayed inside [_SelectedMonthSummary].
class _MetricValue extends StatelessWidget {
  /// Creates a labeled monetary metric.
  const _MetricValue({required this.label, required this.value, required this.color});

  /// Metric caption.
  final String label;

  /// Pre-formatted monetary value.
  final String value;

  /// Semantic foreground color for [value].
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: context.textTheme.labelSmall?.copyWith(color: context.colorScheme.onSurfaceVariant)),
        Text(value, style: context.textTheme.labelMedium?.semiBold.mono.copyWith(color: color)),
      ],
    );
  }
}
