import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../models/models.dart';

/// Default ISO 4217 currency code preselected for new wallets.
const _defaultCurrencyCode = 'VND';

/// Maximum number of lines allowed for helper text beneath form fields.
const _helperMaxLines = 2;

/// Outer diameter of each selectable wallet color swatch.
const _colorSwatchSize = 32.0;

/// Border width applied to color swatch outlines.
const _swatchBorderWidth = 1.5;

/// Alpha value applied to the default swatch border when unselected.
const _swatchBorderAlpha = 0.25;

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
      initialColor: mode == WalletFormMode.edit ? wallet?.color : null,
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
    this.initialColor,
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

  /// Optional initial hex display color.
  final String? initialColor;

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

  /// Controller owning the manual hex color code input.
  late final TextEditingController _colorHexController;

  /// Selected wallet classification.
  late WalletType _selectedType;

  /// Selected ISO 4217 currency code.
  late String _selectedCurrencyCode;

  /// Whether this wallet's balance should be counted in the Home total balance.
  late bool _includeInTotal;

  /// Optional hex display color selected by the user.
  String? _selectedColor;

  /// Inline validation error shown beneath the name field after an invalid submit.
  String? _nameError;

  /// Inline validation error shown beneath the opening balance field after an invalid submit.
  String? _openingBalanceError;

  /// Inline validation error shown beneath the hex color field after an invalid submit.
  String? _colorError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _openingBalanceController = TextEditingController(text: widget.initialOpeningBalance);
    _selectedType = widget.initialType;
    _selectedCurrencyCode = widget.initialCurrencyCode.trim().toUpperCase();
    _includeInTotal = widget.initialIncludeInTotal;
    final initialHex = widget.initialColor?.trim().toUpperCase();
    _selectedColor = (initialHex == null || initialHex.isEmpty) ? null : initialHex;
    _colorHexController = TextEditingController(text: _selectedColor ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _openingBalanceController.dispose();
    _colorHexController.dispose();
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
      color: _selectedColor,
    );

    String? nextNameError;
    if (draft.isNameEmpty) {
      nextNameError = l10n.common_error_required;
    } else if (draft.isNameTooLong) {
      nextNameError = l10n.settings_wallets_nameTooLong;
    }

    final nextBalanceError = draft.isOpeningBalanceInvalid ? l10n.settings_wallets_openingBalanceInvalid : null;
    final nextColorError = draft.isColorInvalid ? l10n.settings_wallets_colorInvalid : null;

    if (nextNameError != null || nextBalanceError != null || nextColorError != null || !draft.isValid) {
      setState(() {
        _nameError = nextNameError;
        _openingBalanceError = nextBalanceError;
        _colorError = nextColorError;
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
        color: draft.normalizedColor,
      ),
    );
  }

  /// Resolves the default semantic color for [type].
  Color _defaultColorForType(BuildContext context, WalletType type) {
    final colors = context.colorScheme;
    final financial = context.financialColors;
    return switch (type) {
      WalletType.cash => financial.warning,
      WalletType.bank => colors.tertiary,
      WalletType.eWallet => colors.primary,
      WalletType.creditCard => financial.negative,
      WalletType.savings => financial.positive,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final currencies = WalletFormDraft.availableCurrencies(_selectedCurrencyCode);
    final defaultColor = _defaultColorForType(context, _selectedType);
    final normalizedSelectedColor = _selectedColor?.trim().toUpperCase();
    final isSelectedHexValid =
        normalizedSelectedColor != null && RegExp(r'^#?[0-9A-F]{6}$').hasMatch(normalizedSelectedColor);
    final canonicalSelectedHex = isSelectedHexValid
        ? (normalizedSelectedColor.startsWith('#') ? normalizedSelectedColor : '#$normalizedSelectedColor')
        : null;
    final colorChoices = <String>[
      ...presetCategoryColors,
      if (canonicalSelectedHex != null && !presetCategoryColors.contains(canonicalSelectedHex)) canonicalSelectedHex,
    ];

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
              AppGaps.contentBlock,
              Text(
                l10n.settings_categories_colorLabel,
                style: context.textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
              AppGaps.items,
              Wrap(
                spacing: AppGapSize.inlineItems,
                runSpacing: AppGapSize.inlineItems,
                children: [
                  _WalletColorSwatch(
                    key: Key(AppKeys.workspaceSettings.walletColorDefault),
                    tooltip: l10n.settings_categories_colorDefault,
                    color: defaultColor,
                    isSelected: normalizedSelectedColor == null || normalizedSelectedColor.isEmpty,
                    onTap: () {
                      _colorHexController.clear();
                      setState(() {
                        _selectedColor = null;
                        _colorError = null;
                      });
                    },
                  ),
                  for (final hex in colorChoices)
                    _WalletColorSwatch(
                      key: Key(AppKeys.workspaceSettings.walletColorOption(hex)),
                      tooltip: hex,
                      color: resolveOptionalHexColor(hex, fallback: defaultColor),
                      isSelected: canonicalSelectedHex == hex,
                      onTap: () {
                        _colorHexController.value = TextEditingValue(
                          text: hex,
                          selection: TextSelection.collapsed(offset: hex.length),
                        );
                        setState(() {
                          _selectedColor = hex;
                          _colorError = null;
                        });
                      },
                    ),
                ],
              ),
              AppGaps.items,
              TextField(
                key: Key(AppKeys.workspaceSettings.walletColorHexField),
                controller: _colorHexController,
                textCapitalization: TextCapitalization.characters,
                onChanged: (value) {
                  final trimmed = value.trim();
                  setState(() {
                    _selectedColor = trimmed.isEmpty ? null : trimmed.toUpperCase();
                    _colorError = null;
                  });
                },
                decoration: InputDecoration(
                  labelText: l10n.settings_wallets_colorHexLabel,
                  hintText: l10n.settings_wallets_colorHexHint,
                  errorText: _colorError,
                  border: const OutlineInputBorder(),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(AppGapSize.inlineControl),
                    child: SizedBox.square(
                      dimension: AppSize.colorDotSize,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: resolveOptionalHexColor(_selectedColor, fallback: defaultColor),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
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

/// Interactive color swatch button used in the wallet form dialog.
class _WalletColorSwatch extends StatelessWidget {
  /// Creates a wallet color swatch option.
  const _WalletColorSwatch({
    required this.tooltip,
    required this.color,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  /// Tooltip describing the swatch.
  final String tooltip;

  /// Display color rendered inside the swatch.
  final Color color;

  /// Whether this swatch is currently selected.
  final bool isSelected;

  /// Callback invoked when the user taps the swatch.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: _colorSwatchSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? colors.onSurface : colors.outlineVariant.withValues(alpha: _swatchBorderAlpha),
                width: _swatchBorderWidth,
              ),
            ),
            child: isSelected
                ? Icon(LucideIcons.check, size: AppSize.smallIconSize, color: colors.onPrimary)
                : null,
          ),
        ),
      ),
    );
  }
}
