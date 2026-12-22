import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../models/models.dart';

/// Default ISO 4217 currency code preselected for new wallets.
const _defaultCurrencyCode = 'VND';

/// Maximum number of lines allowed for helper text beneath form fields.
const _helperMaxLines = 2;

/// Opens a modal dialog for creating or editing a [Wallet].
///
/// Returns a validated [WalletFormResult] when confirmed, or `null` if cancelled.
Future<WalletFormResult?> showWalletFormDialog(
  BuildContext context, {
  required WalletFormMode mode,
  Wallet? wallet,
  String defaultCurrencyCode = _defaultCurrencyCode,
}) {
  final initialCurrency = mode == WalletFormMode.edit
      ? (wallet?.currencyCode ?? defaultCurrencyCode)
      : defaultCurrencyCode;
  final initialOpeningBalance = mode == WalletFormMode.edit && wallet != null
      ? formatMinorAmountForInput(wallet.openingBalanceMinor, initialCurrency)
      : '0';
  final isCurrencyLocked = mode == WalletFormMode.edit && (wallet?.transactionCount ?? 0) > 0;

  return showDialog<WalletFormResult>(
    context: context,
    builder: (_) => _WalletFormDialog(
      mode: mode,
      initialName: mode == WalletFormMode.edit ? (wallet?.name ?? '') : '',
      initialType: mode == WalletFormMode.edit ? (wallet?.type ?? WalletType.cash) : WalletType.cash,
      initialCurrencyCode: initialCurrency,
      initialOpeningBalance: initialOpeningBalance,
      initialIncludeInTotal: mode == WalletFormMode.edit ? (wallet?.includeInTotal ?? true) : true,
      isCurrencyLocked: isCurrencyLocked,
    ),
  );
}

/// Stateful modal form for creating or editing a wallet.
class _WalletFormDialog extends StatefulWidget {
  /// Creates the wallet form dialog widget.
  const _WalletFormDialog({
    required this.mode,
    required this.initialName,
    required this.initialType,
    required this.initialCurrencyCode,
    required this.initialOpeningBalance,
    required this.initialIncludeInTotal,
    required this.isCurrencyLocked,
  });

  /// Form operation mode controlling labels and submit text.
  final WalletFormMode mode;

  /// Initial value for the wallet name field.
  final String initialName;

  /// Initial wallet classification.
  final WalletType initialType;

  /// Initial ISO 4217 currency code.
  final String initialCurrencyCode;

  /// Initial formatted opening balance string.
  final String initialOpeningBalance;

  /// Initial flag indicating whether this wallet is included in the total balance.
  final bool initialIncludeInTotal;

  /// Whether the currency dropdown must be disabled.
  final bool isCurrencyLocked;

  @override
  State<_WalletFormDialog> createState() => _WalletFormDialogState();
}

/// State managing text controller ownership and form validation for [_WalletFormDialog].
class _WalletFormDialogState extends State<_WalletFormDialog> {
  /// Controller owning the editable wallet name text.
  late final TextEditingController _nameController;

  /// Controller owning the editable opening balance text.
  late final TextEditingController _openingBalanceController;

  /// Selected wallet classification.
  late WalletType _selectedType;

  /// Selected ISO 4217 currency code.
  late String _selectedCurrencyCode;

  /// Whether this wallet's balance should be counted in the Home total balance.
  late bool _includeInTotal;

  /// Inline validation error shown beneath the name field after an invalid submit.
  String? _nameError;

  /// Inline validation error shown beneath the opening balance field after an invalid submit.
  String? _openingBalanceError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _openingBalanceController = TextEditingController(text: widget.initialOpeningBalance);
    _selectedType = widget.initialType;
    _selectedCurrencyCode = widget.initialCurrencyCode.trim().toUpperCase();
    _includeInTotal = widget.initialIncludeInTotal;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    super.dispose();
  }

  /// Validates the current draft and pops a [WalletFormResult] when valid.
  void _submit() {
    final l10n = context.l10n;
    final draft = WalletFormDraft(
      name: _nameController.text,
      type: _selectedType,
      currencyCode: _selectedCurrencyCode,
      openingBalanceInput: _openingBalanceController.text,
      includeInTotal: _includeInTotal,
    );

    String? nextNameError;
    if (draft.isNameEmpty) {
      nextNameError = l10n.common_error_required;
    } else if (draft.isNameTooLong) {
      nextNameError = l10n.settings_wallets_nameTooLong;
    }

    final nextBalanceError = draft.isOpeningBalanceInvalid ? l10n.settings_wallets_openingBalanceInvalid : null;

    if (nextNameError != null || nextBalanceError != null || !draft.isValid) {
      setState(() {
        _nameError = nextNameError;
        _openingBalanceError = nextBalanceError;
      });
      return;
    }

    Navigator.of(context).pop(
      WalletFormResult(
        name: draft.normalizedName,
        type: draft.type,
        currencyCode: draft.normalizedCurrencyCode,
        openingBalanceMinor: draft.openingBalanceMinor!,
        includeInTotal: draft.includeInTotal,
        icon: WalletFormDraft.defaultIconForType(draft.type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currencies = WalletFormDraft.availableCurrencies(_selectedCurrencyCode);

    final title = widget.mode == WalletFormMode.create
        ? l10n.settings_wallets_createTitle
        : l10n.settings_wallets_editTitle;
    final submitLabel = widget.mode == WalletFormMode.create
        ? l10n.settings_wallets_createSubmit
        : l10n.settings_wallets_editSubmit;

    return AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: Key(AppKeys.workspaceSettings.walletNameField),
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.settings_wallets_nameLabel,
                  hintText: l10n.settings_wallets_nameHint,
                  errorText: _nameError,
                  border: const OutlineInputBorder(),
                ),
              ),
              AppGaps.contentBlock,
              DropdownMenu<WalletType>(
                key: Key(AppKeys.workspaceSettings.walletTypeField),
                initialSelection: _selectedType,
                expandedInsets: EdgeInsets.zero,
                menuHeight: AppSize.dropdownMenuMaxHeight,
                requestFocusOnTap: false,
                enableFilter: false,
                enableSearch: false,
                label: Text(l10n.settings_wallets_typeLabel),
                inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                dropdownMenuEntries: [
                  for (final type in WalletType.values)
                    DropdownMenuEntry<WalletType>(value: type, label: l10n.walletTypeLabel(type)),
                ],
                onSelected: (value) {
                  if (value != null && value != _selectedType) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              AppGaps.contentBlock,
              DropdownButtonFormField<String>(
                key: Key(AppKeys.workspaceSettings.walletCurrencyField),
                initialValue: _selectedCurrencyCode,
                decoration: InputDecoration(
                  labelText: l10n.settings_wallets_currencyLabel,
                  helperText: widget.isCurrencyLocked ? l10n.settings_wallets_currencyLockedHint : null,
                  helperMaxLines: _helperMaxLines,
                  border: const OutlineInputBorder(),
                ),
                items: [for (final code in currencies) DropdownMenuItem<String>(value: code, child: Text(code))],
                onChanged: widget.isCurrencyLocked
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _selectedCurrencyCode = value;
                            _openingBalanceError = null;
                          });
                        }
                      },
              ),
              AppGaps.contentBlock,
              TextField(
                key: Key(AppKeys.workspaceSettings.walletOpeningBalanceField),
                controller: _openingBalanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_openingBalanceError != null) {
                    setState(() => _openingBalanceError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.settings_wallets_openingBalanceLabel,
                  hintText: l10n.settings_wallets_openingBalanceHint,
                  helperText: widget.mode == WalletFormMode.edit ? l10n.settings_wallets_openingBalanceEditHint : null,
                  helperMaxLines: _helperMaxLines,
                  errorText: _openingBalanceError,
                  suffixText: _selectedCurrencyCode,
                  border: const OutlineInputBorder(),
                ),
              ),
              AppGaps.contentBlock,
              SwitchListTile(
                key: Key(AppKeys.workspaceSettings.walletIncludeInTotalSwitch),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settings_wallets_includeInTotalLabel),
                subtitle: Text(l10n.settings_wallets_includeInTotalSubtitle),
                value: _includeInTotal,
                onChanged: (value) => setState(() => _includeInTotal = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          key: Key(AppKeys.workspaceSettings.walletFormCancelButton),
          variant: AppButtonVariant.tertiary,
          label: l10n.common_cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton(
          key: Key(AppKeys.workspaceSettings.walletFormSubmitButton),
          variant: AppButtonVariant.primary,
          label: submitLabel,
          onPressed: _submit,
        ),
      ],
    );
  }
}
