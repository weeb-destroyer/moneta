import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../widgets/widgets.dart';

/// Opens a confirmation dialog before permanently deleting the reminder named [title].
Future<bool> showDeleteReminderDialog(BuildContext context, {required String title}) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.reminders_deleteTitle),
      content: Text(l10n.reminders_deleteConfirmation(title)),
      actions: [
        AppButton(
          key: Key(AppKeys.reminders.deleteCancelButton),
          variant: AppButtonVariant.tertiary,
          label: l10n.common_cancel,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        AppButton(
          key: Key(AppKeys.reminders.deleteConfirmButton),
          variant: AppButtonVariant.primary,
          tone: AppButtonTone.danger,
          label: l10n.reminders_deleteConfirm,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
