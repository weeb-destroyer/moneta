import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../models/models.dart';

/// Earliest selectable year in the ledger month picker by default.
const _minPickerYear = 2000;

/// Number of years ahead of the current year selectable in the ledger month picker by default.
const _maxPickerYearOffset = 5;

/// Number of month tiles arranged per horizontal row in the month grid.
const _monthsPerRow = 3;

/// Number of rows required to display all twelve calendar months.
const _monthRowCount = 4;

/// Hairline border width for month tiles and the year header container.
const _hairlineWidth = 1.0;

/// Single-line cap for localized month labels inside grid tiles.
const _singleLine = 1;

/// Index of the first character in a formatted month label.
const _firstCharIndex = 0;

/// Index of the second character in a formatted month label.
const _secondCharIndex = 1;

/// Step increment applied when navigating between adjacent years.
const _yearStep = 1;

/// Opens a modal month-and-year picker dialog initialized to [initialMonth] and returns the chosen [LedgerMonth].
Future<LedgerMonth?> showLedgerMonthPickerDialog(
  BuildContext context, {
  required LedgerMonth initialMonth,
  int? minYear,
  int? maxYear,
}) {
  final currentYear = DateTime.now().year;
  final effectiveMinYear = math.min(minYear ?? _minPickerYear, initialMonth.year);
  final effectiveMaxYear = math.max(maxYear ?? (currentYear + _maxPickerYearOffset), initialMonth.year);

  return showDialog<LedgerMonth>(
    context: context,
    builder: (_) =>
        _LedgerMonthPickerDialog(initialMonth: initialMonth, minYear: effectiveMinYear, maxYear: effectiveMaxYear),
  );
}

/// Modal dialog allowing direct selection of a calendar year and month for the ledger filter.
class _LedgerMonthPickerDialog extends StatefulWidget {
  /// Creates the ledger month picker dialog.
  const _LedgerMonthPickerDialog({required this.initialMonth, required this.minYear, required this.maxYear});

  /// Month currently active in the ledger filter when the dialog opens.
  final LedgerMonth initialMonth;

  /// Earliest selectable calendar year (inclusive).
  final int minYear;

  /// Latest selectable calendar year (inclusive).
  final int maxYear;

  @override
  State<_LedgerMonthPickerDialog> createState() => _LedgerMonthPickerDialogState();
}

/// State managing the currently browsed year in [_LedgerMonthPickerDialog].
class _LedgerMonthPickerDialogState extends State<_LedgerMonthPickerDialog> {
  /// Year currently displayed in the month grid.
  late int _displayedYear;

  @override
  void initState() {
    super.initState();
    _displayedYear = widget.initialMonth.year;
  }

  /// Formats [month] (1 through 12) as a localized short month label with an uppercase leading character.
  String _formatMonthLabel(DateFormat formatter, int month) {
    final formatted = formatter.format(DateTime(_displayedYear, month));
    if (formatted.isEmpty) return formatted;
    return '${formatted[_firstCharIndex].toUpperCase()}${formatted.substring(_secondCharIndex)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final currentMonth = LedgerMonth.current();
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final monthFormatter = DateFormat.MMM(localeTag);
    final canGoPreviousYear = _displayedYear > widget.minYear;
    final canGoNextYear = _displayedYear < widget.maxYear;

    return AlertDialog(
      title: Text(l10n.common_selectMonth),
      content: SizedBox(
        width: AppContentWidth.narrow,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: AppCorner.compactControl,
                  border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
                ),
                child: Row(
                  children: [
                    IconButton(
                      key: Key(AppKeys.ledger.monthPickerPreviousYearButton),
                      tooltip: l10n.ledger_previousYear,
                      onPressed: canGoPreviousYear ? () => setState(() => _displayedYear -= _yearStep) : null,
                      icon: const Icon(LucideIcons.chevronLeft, size: AppSize.smallIconSize),
                    ),
                    Expanded(
                      child: Text(
                        '$_displayedYear',
                        textAlign: TextAlign.center,
                        style: context.textTheme.titleMedium?.semiBold.copyWith(
                          color: colors.onSurface,
                          fontFamily: AppFontFamily.mono,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Key(AppKeys.ledger.monthPickerNextYearButton),
                      tooltip: l10n.ledger_nextYear,
                      onPressed: canGoNextYear ? () => setState(() => _displayedYear += _yearStep) : null,
                      icon: const Icon(LucideIcons.chevronRight, size: AppSize.smallIconSize),
                    ),
                  ],
                ),
              ),
              AppGaps.contentBlock,
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var row = 0; row < _monthRowCount; row++) ...[
                    if (row > 0) AppGaps.items,
                    Row(
                      children: [
                        for (var col = 0; col < _monthsPerRow; col++) ...[
                          if (col > 0) AppGaps.inlineItems,
                          Expanded(
                            child: _MonthTile(
                              month: row * _monthsPerRow + col + _yearStep,
                              label: _formatMonthLabel(monthFormatter, row * _monthsPerRow + col + _yearStep),
                              isSelected:
                                  _displayedYear == widget.initialMonth.year &&
                                  (row * _monthsPerRow + col + _yearStep) == widget.initialMonth.month,
                              isCurrentMonth:
                                  _displayedYear == currentMonth.year &&
                                  (row * _monthsPerRow + col + _yearStep) == currentMonth.month,
                              onTap: () => Navigator.of(
                                context,
                              ).pop(LedgerMonth(year: _displayedYear, month: row * _monthsPerRow + col + _yearStep)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          key: Key(AppKeys.ledger.monthPickerCurrentMonthButton),
          variant: AppButtonVariant.tertiary,
          label: l10n.ledger_currentMonth,
          onPressed: () => Navigator.of(context).pop(currentMonth),
        ),
        AppButton(
          key: Key(AppKeys.ledger.monthPickerCancelButton),
          variant: AppButtonVariant.tertiary,
          label: l10n.common_cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Interactive calendar month cell rendered inside [_LedgerMonthPickerDialog].
class _MonthTile extends StatelessWidget {
  /// Creates a selectable month tile.
  const _MonthTile({
    required this.month,
    required this.label,
    required this.isSelected,
    required this.isCurrentMonth,
    required this.onTap,
  });

  /// One-indexed calendar month represented by this tile.
  final int month;

  /// Localized short month label displayed inside the tile.
  final String label;

  /// Whether this tile matches the currently selected ledger month.
  final bool isSelected;

  /// Whether this tile matches the current local calendar month.
  final bool isCurrentMonth;

  /// Callback invoked when the user selects this month.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    final backgroundColor = isSelected
        ? colors.primary
        : isCurrentMonth
        ? colors.primaryContainer
        : colors.surfaceContainerLowest;
    final foregroundColor = isSelected
        ? colors.onPrimary
        : isCurrentMonth
        ? colors.onPrimaryContainer
        : colors.onSurface;
    final borderColor = isSelected || isCurrentMonth ? colors.primary : colors.outlineVariant;
    final labelStyle =
        (isSelected || isCurrentMonth ? context.textTheme.labelLarge?.semiBold : context.textTheme.labelLarge)
            ?.copyWith(color: foregroundColor);

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: AppCorner.compactControl,
          side: BorderSide(color: borderColor, width: _hairlineWidth),
        ),
        child: InkWell(
          key: Key(AppKeys.ledger.monthPickerOption(month)),
          borderRadius: AppCorner.compactControl,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.buttonHeight),
            child: Center(
              child: Padding(
                padding: AppInsets.segmentedTab,
                child: Text(label, maxLines: _singleLine, overflow: TextOverflow.ellipsis, style: labelStyle),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
