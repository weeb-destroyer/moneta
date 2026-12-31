import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../ledger/models/models.dart';
import '../../ledger/widgets/month_picker_dialog.dart';
import '../bloc/reports_bloc.dart';

/// Hairline border width for the month switcher container.
const _hairlineWidth = 1.0;

/// Header row for the financial reports screen displaying title, subtitle, and calendar month controls.
class ReportHeader extends StatelessWidget {
  /// Creates the reports screen header.
  const ReportHeader({required this.isCompact, super.key});

  /// Whether the layout is compact and should stack controls below the title block.
  final bool isCompact;

  /// Opens the shared month picker dialog and dispatches [ReportsEvent.monthChanged] when a new month is chosen.
  Future<void> _openMonthPicker(BuildContext context, LedgerMonth selectedMonth) async {
    final bloc = context.read<ReportsBloc>();
    final pickedMonth = await showLedgerMonthPickerDialog(context, initialMonth: selectedMonth);
    if (pickedMonth == null || pickedMonth == selectedMonth || bloc.isClosed) return;

    bloc.add(ReportsEvent.monthChanged(pickedMonth));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final monthFormat = DateFormat(l10n.settings_monthYear);

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.reports_title, style: context.textTheme.headlineSmall?.bold.copyWith(color: colors.onSurface)),
        AppGaps.textPair,
        Text(l10n.reports_subtitle, style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
      ],
    );

    final monthSwitcher = BlocSelector<ReportsBloc, ReportsState, ({LedgerMonth selectedMonth, bool isLoading})>(
      selector: (state) => (selectedMonth: state.selectedMonth, isLoading: state.isLoading),
      builder: (context, view) {
        final monthLabel = monthFormat.format(view.selectedMonth.startAt);

        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: AppCorner.compactControl,
            border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: Key(AppKeys.reports.previousMonthButton),
                tooltip: l10n.ledger_previousMonth,
                onPressed: view.isLoading
                    ? null
                    : () => context.read<ReportsBloc>().add(ReportsEvent.monthChanged(view.selectedMonth.previous)),
                icon: Icon(LucideIcons.chevronLeft, size: AppSize.smallIconSize, color: colors.onSurface),
              ),
              Tooltip(
                message: l10n.common_selectMonth,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: Key(AppKeys.reports.monthPickerButton),
                    borderRadius: AppCorner.compactControl,
                    onTap: view.isLoading ? null : () => _openMonthPicker(context, view.selectedMonth),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppSize.buttonHeight),
                      child: Padding(
                        padding: AppInsets.segmentedTab,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.calendar,
                              size: AppSize.smallIconSize,
                              color: view.isLoading ? colors.outline : colors.onSurfaceVariant,
                            ),
                            AppGaps.inlineItems,
                            Text(
                              monthLabel,
                              style: context.textTheme.titleSmall?.semiBold.copyWith(
                                color: view.isLoading ? colors.outline : colors.onSurface,
                                fontFamily: AppFontFamily.mono,
                              ),
                            ),
                            AppGaps.tightInlineItems,
                            Icon(
                              LucideIcons.chevronDown,
                              size: AppSize.smallIconSize,
                              color: view.isLoading ? colors.outline : colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                key: Key(AppKeys.reports.nextMonthButton),
                tooltip: l10n.ledger_nextMonth,
                onPressed: view.isLoading
                    ? null
                    : () => context.read<ReportsBloc>().add(ReportsEvent.monthChanged(view.selectedMonth.next)),
                icon: Icon(LucideIcons.chevronRight, size: AppSize.smallIconSize, color: colors.onSurface),
              ),
            ],
          ),
        );
      },
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          titleBlock,
          AppGaps.items,
          Align(alignment: Alignment.centerLeft, child: monthSwitcher),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: titleBlock),
        AppGaps.inlineControl,
        monthSwitcher,
      ],
    );
  }
}
