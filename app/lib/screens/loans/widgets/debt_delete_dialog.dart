import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';

/// Opens a confirmation dialog before deleting a debt and all linked settlements/transactions.
Future<bool> showDeleteDebtDialog(BuildContext context, {required String title}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog(
        title: Text(l10n.loans_deleteDebt_title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
          child: Text(l10n.loans_deleteDebt_message(title)),
        ),
        actions: [
          AppButton(
            key: Key(AppKeys.loans.deleteCancelButton),
            variant: AppButtonVariant.tertiary,
            label: l10n.common_cancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            key: Key(AppKeys.loans.deleteConfirmButton),
            variant: AppButtonVariant.primary,
            tone: AppButtonTone.danger,
            label: l10n.common_delete,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// Opens a confirmation dialog before deleting a settlement and reversing its balance impact.
Future<bool> showDeleteSettlementDialog(BuildContext context, {required String formattedAmount}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog(
        title: Text(l10n.loans_deleteSettlement_title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
          child: Text(l10n.loans_deleteSettlement_message(formattedAmount)),
        ),
        actions: [
          AppButton(
            key: Key(AppKeys.loans.deleteCancelButton),
            variant: AppButtonVariant.tertiary,
            label: l10n.common_cancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            key: Key(AppKeys.loans.deleteConfirmButton),
            variant: AppButtonVariant.primary,
            tone: AppButtonTone.danger,
            label: l10n.common_delete,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
