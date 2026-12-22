import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../models/models.dart';
import 'debt_list_card.dart';

/// Hairline border width for grouped contact cards and dividers.
const _hairlineWidth = 1.0;

/// Renders all debts belonging to a single contact with per-currency net balance headers.
class ContactDebtGroupCard extends StatelessWidget {
  /// Creates a contact-grouped debt card.
  const ContactDebtGroupCard({
    required this.summary,
    required this.isBusy,
    required this.onSettle,
    required this.onEdit,
    required this.onDelete,
    required this.onDeleteSettlement,
    super.key,
  });

  /// Contact aggregate containing its name, open count, per-currency balances, and debt items.
  final ContactDebtSummaryViewModel summary;

  /// Whether an asynchronous loans operation is running.
  final bool isBusy;

  /// Callback invoked when settling a debt.
  final ValueChanged<Debt> onSettle;

  /// Callback invoked when editing a debt.
  final ValueChanged<Debt> onEdit;

  /// Callback invoked when deleting a debt.
  final ValueChanged<Debt> onDelete;

  /// Callback invoked when deleting a settlement.
  final void Function(Debt debt, DebtSettlement settlement) onDeleteSettlement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final financial = context.financialColors;
    final displayName = summary.contactName.isEmpty ? l10n.loans_contact_unknown : summary.contactName;

    return Card(
      key: Key(AppKeys.loans.contactGroupCard(summary.contactId)),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox.square(
                  dimension: AppSize.smallThumbnailSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: AppCorner.badge),
                    child: Icon(LucideIcons.user, size: AppSize.navIconSize, color: colors.onPrimaryContainer),
                  ),
                ),
                AppGaps.inlineControl,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayName,
                        style: context.textTheme.titleMedium?.semiBold.copyWith(color: colors.onSurface),
                      ),
                      AppGaps.textPair,
                      Text(
                        l10n.loans_contact_openCount(summary.openCount),
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final balance in summary.balancesByCurrency)
                      Text(
                        formatMinorCurrency(balance.netMinor, balance.currencyCode),
                        style: context.textTheme.titleSmall?.semiBold.copyWith(
                          color: balance.netMinor > 0
                              ? financial.positive
                              : balance.netMinor < 0
                              ? financial.negative
                              : colors.onSurfaceVariant,
                          fontFamily: AppFontFamily.mono,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            AppGaps.contentBlock,
            Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            for (var index = 0; index < summary.debts.length; index++) ...[
              DebtItemTile(
                debt: summary.debts[index],
                contactName: displayName,
                showContactName: false,
                isBusy: isBusy,
                onSettle: () => onSettle(summary.debts[index]),
                onEdit: () => onEdit(summary.debts[index]),
                onDelete: () => onDelete(summary.debts[index]),
                onDeleteSettlement: (settlement) => onDeleteSettlement(summary.debts[index], settlement),
              ),
              if (index < summary.debts.length - 1)
                Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
            ],
          ],
        ),
      ),
    );
  }
}
