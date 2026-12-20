import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';

/// Opens a confirmation dialog before permanently deleting [category].
///
/// Returns `true` when the user confirms deletion, or `false` if dismissed or cancelled.
Future<bool> showDeleteCategoryDialog(BuildContext context, Category category) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog(
        title: Text(l10n.settings_categories_deleteTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
          child: Text(l10n.settings_categories_deleteConfirmMessage(category.name)),
        ),
        actions: [
          AppButton(
            key: Key(AppKeys.workspaceSettings.deleteCategoryCancelButton),
            variant: AppButtonVariant.tertiary,
            label: l10n.common_cancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton(
            key: Key(AppKeys.workspaceSettings.deleteCategoryConfirmButton),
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
