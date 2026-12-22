import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../../../widgets/widgets.dart';

/// Hairline border width for debt rows and dividers.
const _hairlineWidth = 1.0;

/// Single-line cap for titles and metadata badges.
const _singleLine = 1;

/// Number of days before [Debt.dueAt] when a due-soon warning badge appears.
const _dueSoonThresholdDays = 7;

/// Fixed width for the settlement date column.
const _settlementDateColumnWidth = 84.0;

/// Fixed width for the settlement principal amount column.
const _settlementPrincipalColumnWidth = 112.0;

/// Renders a single [Debt] item with payment progress, due-date warnings, actions, and expandable settlements.
class DebtItemTile extends StatefulWidget {
  /// Creates a debt item tile.
  const DebtItemTile({
    required this.debt,
    required this.contactName,
    required this.isBusy,
    required this.onSettle,
    required this.onEdit,
    required this.onDelete,
    required this.onDeleteSettlement,
    this.showContactName = true,
    super.key,
  });

  /// Debt record rendered by this tile.
  final Debt debt;

  /// Display name of the linked counterparty contact.
  final String contactName;

  /// Whether an asynchronous loans operation is currently in progress.
  final bool isBusy;

  /// Whether to include [contactName] in the subtitle (hidden inside contact-grouped cards).
  final bool showContactName;

  /// Callback invoked when the user taps Collect/Repay.
  final VoidCallback onSettle;

  /// Callback invoked when the user taps Edit.
  final VoidCallback onEdit;

  /// Callback invoked when the user taps Delete.
  final VoidCallback onDelete;

  /// Callback invoked when the user deletes a settlement entry.
  final ValueChanged<DebtSettlement> onDeleteSettlement;

  @override
  State<DebtItemTile> createState() => _DebtItemTileState();
}

/// Manages the local expanded/collapsed state for a debt's settlement history list.
class _DebtItemTileState extends State<DebtItemTile> {
  /// Whether the nested settlement history is expanded.
  bool _showSettlements = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final dateFormat = DateFormat(l10n.settings_shortDate);

    final debt = widget.debt;
    final isReceivable = debt.direction == DebtDirection.receivable;
    final isSettled = debt.status == DebtStatus.settled;
    final paidMinor = debt.principalMinor - debt.remainingMinor;
    final totalInterestMinor = debt.settlements.fold<int>(0, (sum, settlement) => sum + settlement.interestMinor);
    final progress = debt.principalMinor == 0 ? 1.0 : (paidMinor / debt.principalMinor).clamp(0.0, 1.0);
    final accentColor = isReceivable ? financial.positive : financial.negative;
    final badgeBg = isReceivable ? financial.positiveContainer : financial.negativeContainer;
    final badgeFg = isReceivable ? financial.onPositiveContainer : financial.onNegativeContainer;

    final dueBadge = _resolveDueBadge(context, debt);
    final subtitleParts = <String>[
      if (widget.showContactName && widget.contactName.isNotEmpty) widget.contactName,
      l10n.debtDirectionLabel(debt.direction),
      l10n.loans_issued_label(dateFormat.format(debt.issuedAt.toLocal())),
      if (debt.dueAt != null) l10n.loans_due_label(dateFormat.format(debt.dueAt!.toLocal())),
    ];

    return Padding(
      key: Key(AppKeys.loans.debtRow(debt.id)),
      padding: AppInsets.listRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: AppSize.smallThumbnailSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: badgeBg, borderRadius: AppCorner.badge),
                  child: Icon(
                    isReceivable ? LucideIcons.handCoins : LucideIcons.landmark,
                    size: AppSize.navIconSize,
                    color: badgeFg,
                  ),
                ),
              ),
              AppGaps.inlineControl,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: AppGapSize.inlineItems,
                      runSpacing: AppGapSize.textPair,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          debt.title,
                          maxLines: _singleLine,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                        ),
                        _StatusChip(
                          label: l10n.debtStatusLabel(debt.status),
                          backgroundColor: isSettled ? colors.surfaceContainerHigh : badgeBg,
                          foregroundColor: isSettled ? colors.onSurfaceVariant : badgeFg,
                        ),
                        if (debt.originTransactionId == null)
                          _StatusChip(
                            label: l10n.loans_legacyBadge,
                            backgroundColor: colors.surfaceContainerHigh,
                            foregroundColor: colors.onSurfaceVariant,
                          ),
                        ?dueBadge,
                      ],
                    ),
                    AppGaps.textPair,
                    Text(
                      subtitleParts.join(' · '),
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    if (debt.note != null && debt.note!.isNotEmpty) ...[
                      AppGaps.textPair,
                      Text(debt.note!, style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
              AppGaps.inlineControl,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.loans_remaining_label,
                    style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  Text(
                    formatMinorCurrency(debt.remainingMinor, debt.currencyCode),
                    style: context.textTheme.titleSmall?.semiBold.copyWith(
                      color: isSettled ? colors.onSurfaceVariant : accentColor,
                      fontFamily: AppFontFamily.mono,
                    ),
                  ),
                ],
              ),
            ],
          ),
          AppGaps.items,
          ClipRRect(
            borderRadius: AppCorner.compactControl,
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: colors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(isSettled ? colors.outline : accentColor),
            ),
          ),
          AppGaps.textPair,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppGapSize.inlineItems,
            runSpacing: AppGapSize.inlineItems,
            children: [
              Wrap(
                spacing: AppGapSize.inlineItems,
                runSpacing: AppGapSize.textPair,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.loans_progress_label(
                      formatMinorCurrency(paidMinor, debt.currencyCode),
                      formatMinorCurrency(debt.principalMinor, debt.currencyCode),
                    ),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontFamily: AppFontFamily.mono,
                    ),
                  ),
                  if (totalInterestMinor > 0)
                    Text(
                      isReceivable
                          ? l10n.loans_totalInterestCollected(
                              formatMinorCurrency(totalInterestMinor, debt.currencyCode),
                            )
                          : l10n.loans_totalInterestPaid(formatMinorCurrency(totalInterestMinor, debt.currencyCode)),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontFamily: AppFontFamily.mono,
                      ),
                    ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (debt.settlements.isNotEmpty)
                    AppButton(
                      key: Key(AppKeys.loans.toggleSettlementsButton(debt.id)),
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.tertiary,
                      label: l10n.loans_action_settlements(debt.settlements.length),
                      onPressed: () => setState(() => _showSettlements = !_showSettlements),
                    ),
                  if (!isSettled) ...[
                    AppButton(
                      key: Key(AppKeys.loans.settleDebtButton(debt.id)),
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.secondary,
                      label: isReceivable ? l10n.loans_action_collect : l10n.loans_action_repay,
                      onPressed: widget.isBusy ? null : widget.onSettle,
                    ),
                  ],
                  IconButton(
                    key: Key(AppKeys.loans.editDebtButton(debt.id)),
                    tooltip: l10n.settings_action_edit,
                    onPressed: widget.isBusy ? null : widget.onEdit,
                    icon: const Icon(LucideIcons.pencil, size: AppSize.smallIconSize),
                  ),
                  IconButton(
                    key: Key(AppKeys.loans.deleteDebtButton(debt.id)),
                    tooltip: l10n.settings_action_delete,
                    onPressed: widget.isBusy ? null : widget.onDelete,
                    icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
                  ),
                ],
              ),
            ],
          ),
          if (_showSettlements && debt.settlements.isNotEmpty) ...[
            AppGaps.items,
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: AppCorner.compactControl,
                border: Border.all(color: colors.outlineVariant, width: _hairlineWidth),
              ),
              child: Padding(
                padding: AppInsets.segmentedTab,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < debt.settlements.length; index++) ...[
                      _SettlementRow(
                        settlement: debt.settlements[index],
                        currencyCode: debt.currencyCode,
                        dateFormat: dateFormat,
                        isBusy: widget.isBusy,
                        onDelete: () => widget.onDeleteSettlement(debt.settlements[index]),
                      ),
                      if (index < debt.settlements.length - 1)
                        Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Builds an overdue or due-soon warning badge when applicable for an open debt.
  Widget? _resolveDueBadge(BuildContext context, Debt debt) {
    if (debt.status == DebtStatus.settled || debt.dueAt == null) return null;
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueLocal = debt.dueAt!.toLocal();
    final dueDay = DateTime(dueLocal.year, dueLocal.month, dueLocal.day);
    final diffDays = dueDay.difference(today).inDays;

    if (diffDays < 0) {
      return _StatusChip(
        label: l10n.loans_due_overdue,
        backgroundColor: colors.errorContainer,
        foregroundColor: colors.onErrorContainer,
      );
    }
    if (diffDays <= _dueSoonThresholdDays) {
      return _StatusChip(
        label: l10n.loans_due_soon,
        backgroundColor: financial.warningContainer,
        foregroundColor: financial.onWarningContainer,
      );
    }
    return null;
  }
}

/// Compact pill badge used for debt status, legacy indicator, and due-date warnings.
class _StatusChip extends StatelessWidget {
  /// Creates a status chip.
  const _StatusChip({required this.label, required this.backgroundColor, required this.foregroundColor});

  /// Short localized text.
  final String label;

  /// Chip background color.
  final Color backgroundColor;

  /// Chip foreground color.
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: backgroundColor, borderRadius: AppCorner.badge),
      child: Padding(
        padding: AppInsets.segmentedTab,
        child: Text(label, style: context.textTheme.labelSmall?.semiBold.copyWith(color: foregroundColor)),
      ),
    );
  }
}

/// Single nested settlement row inside an expanded debt tile.
class _SettlementRow extends StatelessWidget {
  /// Creates a settlement row.
  const _SettlementRow({
    required this.settlement,
    required this.currencyCode,
    required this.dateFormat,
    required this.isBusy,
    required this.onDelete,
  });

  /// Settlement record.
  final DebtSettlement settlement;

  /// Currency code of the owning debt.
  final String currencyCode;

  /// Short localized date formatter.
  final DateFormat dateFormat;

  /// Whether a loans mutation is running.
  final bool isBusy;

  /// Callback invoked when the delete icon button is tapped.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: _settlementDateColumnWidth,
                    child: Text(
                      dateFormat.format(settlement.settledAt.toLocal()),
                      maxLines: _singleLine,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                  AppGaps.inlineControl,
                  SizedBox(
                    width: _settlementPrincipalColumnWidth,
                    child: Text(
                      formatMinorCurrency(settlement.principalMinor, currencyCode),
                      maxLines: _singleLine,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.semiBold.copyWith(
                        color: colors.onSurface,
                        fontFamily: AppFontFamily.mono,
                      ),
                    ),
                  ),
                  if (settlement.interestMinor > 0) ...[
                    AppGaps.inlineControl,
                    Flexible(
                      child: Text(
                        l10n.loans_settlement_interestBadge(
                          formatMinorCurrency(settlement.interestMinor, currencyCode),
                        ),
                        maxLines: _singleLine,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontFamily: AppFontFamily.mono,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (settlement.note != null && settlement.note!.isNotEmpty) ...[
                AppGaps.textPair,
                Text(settlement.note!, style: context.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
              ],
            ],
          ),
        ),
        IconButton(
          key: Key(AppKeys.loans.deleteSettlementButton(settlement.id)),
          tooltip: l10n.settings_action_delete,
          onPressed: isBusy ? null : onDelete,
          icon: const Icon(LucideIcons.trash2, size: AppSize.smallIconSize),
        ),
      ],
    );
  }
}
