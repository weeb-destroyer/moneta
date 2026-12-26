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
import 'overview_ledger_dropdown.dart';

/// Hairline thickness for card borders and legend dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for header titles and legend labels.
const _singleLine = 1;

/// Minimum card content width enabling the side-by-side chart and legend layout.
const _wideLayoutBreakpoint = 560.0;

/// Outer diameter of the rendered donut chart in logical pixels.
const _donutSize = 200.0;

/// Stroke thickness of each donut ring segment.
const _donutStrokeWidth = 28.0;

/// Extra stroke thickness applied to the currently selected slice.
const _selectedStrokeBoost = 6.0;

/// Angular gap in radians inserted between adjacent donut slices when multiple slices exist.
const _sliceGapRadians = 0.025;

/// Starting angle pointing straight up (12 o'clock).
const _startAngle = -math.pi / 2;

/// Full circle angle in radians.
const _fullCircle = 2 * math.pi;

/// Diameter of each legend color indicator dot.
const _legendDotSize = 10.0;

/// Decimal places shown for category percentages in the legend and chart center.
const _percentDecimals = 1;

/// Minimum number of slices required to draw inter-slice angular gaps.
const _multiSliceThreshold = 2;

/// Background opacity applied to the selected legend row.
const _selectedRowAlpha = 0.45;

/// Dashboard card displaying monthly spending rolled up by parent category as an interactive donut chart.
class ExpenseCategoryDonutCard extends StatefulWidget {
  /// Creates the monthly expense category donut chart card.
  const ExpenseCategoryDonutCard({super.key});

  @override
  State<ExpenseCategoryDonutCard> createState() => _ExpenseCategoryDonutCardState();
}

/// State owning the currently highlighted parent category slice.
class _ExpenseCategoryDonutCardState extends State<ExpenseCategoryDonutCard> {
  /// Identifier of the slice currently selected from the legend, or `null` when showing the overall total.
  String? _selectedCategoryId;

  /// Toggles selection for [categoryId].
  void _toggleSelection(String categoryId) {
    setState(() {
      _selectedCategoryId = _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  /// Resolves the slice color from `slice.colorHex` when valid, falling back to the semantic theme palette.
  Color _colorForSlice(CategoryExpenseSlice slice, int index, BuildContext context) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final palette = <Color>[
      colors.primary,
      financial.positive,
      financial.warning,
      colors.tertiary,
      financial.negative,
      colors.secondary,
      colors.primaryContainer,
      colors.outline,
    ];
    return resolveOptionalHexColor(slice.colorHex, fallback: palette[index % palette.length]);
  }

  /// Formats [percentage] with one decimal digit and trailing `%`.
  String _formatPercent(double percentage) => '${percentage.toStringAsFixed(_percentDecimals)}%';

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;
    final localeName = Localizations.localeOf(context).toString();

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({
        List<Transaction> recentTransactions,
        TransactionDateBasis dateBasis,
        List<Category> categories,
        String? summaryCurrencyCode,
        bool isLoading,
      })
    >(
      selector: (state) => (
        recentTransactions: state.overviewRecentTransactions,
        dateBasis: state.dateBasis,
        categories: state.overviewCategories,
        summaryCurrencyCode: state.overviewSummaryCurrencyCode,
        isLoading: state.isLoading || state.isLoadingRecentTransactions,
      ),
      builder: (context, view) {
        final currentMonth = LedgerMonth.current();
        final monthDate = DateTime(currentMonth.year, currentMonth.month);
        final monthLabel = DateFormat.yMMMM(localeName).format(monthDate);
        final currentMonthTransactions = view.recentTransactions
            .where((tx) {
              final timestamp = switch (view.dateBasis) {
                TransactionDateBasis.transactedAt => tx.transactedAt,
                TransactionDateBasis.incurredAt => tx.incurredAt,
              };
              return currentMonth.contains(timestamp);
            })
            .toList(growable: false);
        final currencyCode = view.summaryCurrencyCode;
        final breakdown = currencyCode == null
            ? CategoryExpenseBreakdown.empty
            : CategoryExpenseBreakdown.fromTransactions(
                transactions: currentMonthTransactions,
                categories: view.categories,
                uncategorizedLabel: l10n.home_overview_expenseChartUncategorized,
              );

        CategoryExpenseSlice? selectedSlice;
        if (_selectedCategoryId != null) {
          for (final slice in breakdown.slices) {
            if (slice.categoryId == _selectedCategoryId) {
              selectedSlice = slice;
              break;
            }
          }
        }

        final sliceColors = [
          for (var i = 0; i < breakdown.slices.length; i++) _colorForSlice(breakdown.slices[i], i, context),
        ];

        return Card(
          key: Key(AppKeys.home.overviewExpenseChartCard),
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
                        child: Icon(LucideIcons.chartPie, size: AppSize.navIconSize, color: colors.onPrimaryContainer),
                      ),
                    ),
                    AppGaps.inlineControl,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.home_overview_expenseChartTitle,
                            maxLines: _singleLine,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                          ),
                          Text(
                            monthLabel,
                            maxLines: _singleLine,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    if (view.isLoading) ...[
                      const AppProgressIndicator(),
                      AppGaps.inlineControl,
                    ],
                    OverviewLedgerDropdown(selectorKey: Key(AppKeys.home.overviewExpenseLedgerSelector)),
                  ],
                ),
                AppGaps.sections,
                if (currencyCode == null)
                  Text(
                    l10n.home_overview_expenseChartMixedCurrency,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  )
                else if (breakdown.slices.isEmpty)
                  Text(
                    l10n.home_overview_expenseChartEmpty,
                    style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= _wideLayoutBreakpoint;
                      final chart = _DonutChartDisplay(
                        slices: breakdown.slices,
                        colors: sliceColors,
                        selectedCategoryId: selectedSlice?.categoryId,
                        centerLabel: selectedSlice?.categoryName ?? l10n.home_overview_expenseChartTotal,
                        centerValue: formatMinorCurrency(
                          selectedSlice?.amountMinor ?? breakdown.totalMinor,
                          currencyCode,
                        ),
                        centerSubLabel: selectedSlice != null ? _formatPercent(selectedSlice.percentage) : null,
                      );
                      final legend = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < breakdown.slices.length; i++) ...[
                            _LegendRow(
                              slice: breakdown.slices[i],
                              color: sliceColors[i],
                              currencyCode: currencyCode,
                              percentageLabel: _formatPercent(breakdown.slices[i].percentage),
                              isSelected: breakdown.slices[i].categoryId == selectedSlice?.categoryId,
                              onTap: () => _toggleSelection(breakdown.slices[i].categoryId),
                            ),
                            if (i < breakdown.slices.length - 1)
                              Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                          ],
                        ],
                      );

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            chart,
                            AppGaps.sections,
                            Expanded(child: legend),
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Center(child: chart),
                          AppGaps.sections,
                          legend,
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Circular donut chart with centered total or selected category summary.
class _DonutChartDisplay extends StatelessWidget {
  /// Creates the donut chart widget.
  const _DonutChartDisplay({
    required this.slices,
    required this.colors,
    required this.selectedCategoryId,
    required this.centerLabel,
    required this.centerValue,
    this.centerSubLabel,
  });

  /// Parent-category slices rendered around the ring.
  final List<CategoryExpenseSlice> slices;

  /// Resolved colors aligned with [slices].
  final List<Color> colors;

  /// Identifier of the highlighted slice, if any.
  final String? selectedCategoryId;

  /// Caption displayed above the primary center value.
  final String centerLabel;

  /// Formatted monetary value displayed in the center of the ring.
  final String centerValue;

  /// Optional percentage subtitle shown when a slice is selected.
  final String? centerSubLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final innerMaxWidth = _donutSize - (_donutStrokeWidth * 2) - AppGapSize.contentGroup;

    return SizedBox.square(
      dimension: _donutSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(_donutSize),
            painter: _DonutRingPainter(
              slices: slices,
              colors: colors,
              selectedCategoryId: selectedCategoryId,
              trackColor: colorScheme.surfaceContainerHighest,
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: innerMaxWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerLabel,
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.textTheme.labelSmall?.medium.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                AppGaps.textPair,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    centerValue,
                    maxLines: _singleLine,
                    style: context.textTheme.titleMedium?.bold.mono.copyWith(color: colorScheme.onSurface),
                  ),
                ),
                if (centerSubLabel != null) ...[
                  AppGaps.textPair,
                  Text(
                    centerSubLabel!,
                    style: context.textTheme.labelSmall?.semiBold.mono.copyWith(color: colorScheme.primary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter rendering the parent-category arcs of the donut ring.
class _DonutRingPainter extends CustomPainter {
  /// Creates the donut ring painter.
  const _DonutRingPainter({
    required this.slices,
    required this.colors,
    required this.selectedCategoryId,
    required this.trackColor,
  });

  /// Slices to draw in clockwise order starting at 12 o'clock.
  final List<CategoryExpenseSlice> slices;

  /// Colors corresponding to each entry in [slices].
  final List<Color> colors;

  /// Optional highlighted slice identifier.
  final String? selectedCategoryId;

  /// Subtle background ring color drawn beneath slices.
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - _donutStrokeWidth - _selectedStrokeBoost) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _donutStrokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final gap = slices.length >= _multiSliceThreshold ? _sliceGapRadians : 0.0;
    var sweepStart = _startAngle;
    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final fullSweep = (slice.percentage / 100.0) * _fullCircle;
      final drawSweep = math.max(0.0, fullSweep - gap);
      final isSelected = slice.categoryId == selectedCategoryId;
      final isDimmed = selectedCategoryId != null && !isSelected;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? _donutStrokeWidth + _selectedStrokeBoost : _donutStrokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = isDimmed ? colors[i].withValues(alpha: 0.35) : colors[i];

      if (drawSweep > 0) {
        canvas.drawArc(rect, sweepStart + gap / 2, drawSweep, false, paint);
      }
      sweepStart += fullSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutRingPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.colors != colors ||
        oldDelegate.selectedCategoryId != selectedCategoryId ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Interactive legend row displaying a parent category's color dot, name, total amount, and share percentage.
class _LegendRow extends StatelessWidget {
  /// Creates a legend row for [slice].
  const _LegendRow({
    required this.slice,
    required this.color,
    required this.currencyCode,
    required this.percentageLabel,
    required this.isSelected,
    required this.onTap,
  });

  /// Parent-category slice represented by this row.
  final CategoryExpenseSlice slice;

  /// Color swatch matching the donut ring arc.
  final Color color;

  /// Currency code used to format `slice.amountMinor`.
  final String currencyCode;

  /// Pre-formatted percentage string (e.g. `42.5%`).
  final String percentageLabel;

  /// Whether this row is currently selected/highlighted.
  final bool isSelected;

  /// Callback invoked when the user taps the row.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return InkWell(
      key: Key(AppKeys.home.overviewExpenseChartSlice(slice.categoryId)),
      onTap: onTap,
      borderRadius: AppCorner.compactControl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isSelected ? colors.primaryContainer.withValues(alpha: _selectedRowAlpha) : null,
          borderRadius: AppCorner.compactControl,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppGapSize.formField, horizontal: AppGapSize.inlineItems),
          child: Row(
            children: [
              SizedBox.square(
                dimension: _legendDotSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ),
              AppGaps.inlineControl,
              Expanded(
                child: Text(
                  slice.categoryName,
                  maxLines: _singleLine,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.semiBold.copyWith(color: colors.onSurface),
                ),
              ),
              AppGaps.inlineControl,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatMinorCurrency(slice.amountMinor, currencyCode),
                    maxLines: _singleLine,
                    style: context.textTheme.bodyMedium?.semiBold.mono.copyWith(color: colors.onSurface),
                  ),
                  Text(
                    percentageLabel,
                    maxLines: _singleLine,
                    style: context.textTheme.labelSmall?.medium.mono.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
