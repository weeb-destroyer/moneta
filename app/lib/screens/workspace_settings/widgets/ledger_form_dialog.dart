import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../models/models.dart';

/// Default ISO 4217 base currency code preselected for new ledgers.
const _defaultCurrencyCode = 'VND';

/// Maximum number of lines allowed for helper text beneath form fields.
const _helperMaxLines = 2;

/// Opens a modal dialog for creating, editing, or duplicating a [Ledger].
///
/// Returns a validated [LedgerFormResult] when confirmed, or `null` if cancelled.
Future<LedgerFormResult?> showLedgerFormDialog(BuildContext context, {required LedgerFormMode mode, Ledger? ledger}) {
  final l10n = context.l10n;
  final initialName = switch (mode) {
    LedgerFormMode.create => '',
    LedgerFormMode.edit => ledger?.name ?? '',
    LedgerFormMode.duplicate => _truncateName(l10n.settings_ledgers_copyName(ledger?.name ?? '')),
  };
  final initialCurrency = ledger?.baseCurrencyCode ?? _defaultCurrencyCode;
  final isCurrencyLocked = mode == LedgerFormMode.edit && (ledger?.transactionCount ?? 0) > 0;

  return showDialog<LedgerFormResult>(
    context: context,
    builder: (_) => _LedgerFormDialog(
      mode: mode,
      initialName: initialName,
      initialCurrencyCode: initialCurrency,
      isCurrencyLocked: isCurrencyLocked,
    ),
  );
}

/// Truncates [value] to [LedgerFormDraft.maxNameLength] characters.
String _truncateName(String value) {
  if (value.length <= LedgerFormDraft.maxNameLength) return value;
  return value.substring(0, LedgerFormDraft.maxNameLength);
}

/// Stateful modal form for creating, editing, or duplicating a ledger.
class _LedgerFormDialog extends StatefulWidget {
  /// Creates the ledger form dialog widget.
  const _LedgerFormDialog({
    required this.mode,
    required this.initialName,
    required this.initialCurrencyCode,
    required this.isCurrencyLocked,
  });

  /// Form operation mode controlling labels and helper text.
  final LedgerFormMode mode;

  /// Initial value for the ledger name field.
  final String initialName;

  /// Initial ISO 4217 base currency code.
  final String initialCurrencyCode;

  /// Whether the base currency dropdown must be disabled.
  final bool isCurrencyLocked;

  @override
  State<_LedgerFormDialog> createState() => _LedgerFormDialogState();
}

/// State managing text controller ownership and form validation for [_LedgerFormDialog].
class _LedgerFormDialogState extends State<_LedgerFormDialog> {
  /// Controller owning the editable ledger name text.
  late final TextEditingController _nameController;

  /// Selected ISO 4217 base currency code.
  late String _selectedCurrencyCode;

  /// Inline validation error shown beneath the name field after an invalid submit.
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedCurrencyCode = widget.initialCurrencyCode.trim().toUpperCase();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Validates the current draft and pops a [LedgerFormResult] when valid.
  void _submit() {
    final l10n = context.l10n;
    final draft = LedgerFormDraft(name: _nameController.text, baseCurrencyCode: _selectedCurrencyCode);

    if (draft.isNameEmpty) {
      setState(() => _nameError = l10n.common_error_required);
      return;
    }

    if (draft.isNameTooLong) {
      setState(() => _nameError = l10n.settings_ledgers_nameTooLong);
      return;
    }

    if (!draft.isValid) {
      setState(() => _nameError = l10n.common_error_required);
      return;
    }

    Navigator.of(
      context,
    ).pop(LedgerFormResult(name: draft.normalizedName, baseCurrencyCode: draft.normalizedCurrencyCode));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final currencies = LedgerFormDraft.availableCurrencies(_selectedCurrencyCode);

    final title = switch (widget.mode) {
      LedgerFormMode.create => l10n.settings_ledgers_createTitle,
      LedgerFormMode.edit => l10n.settings_ledgers_editTitle,
      LedgerFormMode.duplicate => l10n.settings_ledgers_duplicateTitle,
    };

    final submitLabel = switch (widget.mode) {
      LedgerFormMode.create => l10n.settings_ledgers_createSubmit,
      LedgerFormMode.edit => l10n.settings_ledgers_editSubmit,
      LedgerFormMode.duplicate => l10n.settings_ledgers_duplicateSubmit,
    };

    return AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.mode == LedgerFormMode.duplicate) ...[
                Text(
                  l10n.settings_ledgers_duplicateDescription,
                  style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
                AppGaps.contentBlock,
              ],
              TextField(
                key: Key(AppKeys.workspaceSettings.ledgerNameField),
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.settings_ledgers_nameLabel,
                  hintText: l10n.settings_ledgers_nameHint,
                  errorText: _nameError,
                  border: const OutlineInputBorder(),
                ),
              ),
              AppGaps.contentBlock,
              DropdownButtonFormField<String>(
                key: Key(AppKeys.workspaceSettings.ledgerCurrencyField),
                initialValue: _selectedCurrencyCode,
                decoration: InputDecoration(
                  labelText: l10n.settings_ledgers_currencyLabel,
                  helperText: widget.isCurrencyLocked ? l10n.settings_ledgers_currencyLockedHint : null,
                  helperMaxLines: _helperMaxLines,
                  border: const OutlineInputBorder(),
                ),
                items: [for (final code in currencies) DropdownMenuItem<String>(value: code, child: Text(code))],
                onChanged: widget.isCurrencyLocked
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _selectedCurrencyCode = value);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          key: Key(AppKeys.workspaceSettings.ledgerFormCancelButton),
          variant: AppButtonVariant.tertiary,
          label: l10n.common_cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          key: Key(AppKeys.workspaceSettings.ledgerFormSubmitButton),
          variant: AppButtonVariant.primary,
          label: submitLabel,
          onPressed: _submit,
        ),
      ],
    );
  }
}
