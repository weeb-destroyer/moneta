import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../models/models.dart';
import '../../../widgets/widgets.dart';
import '../bloc/ledger_bloc.dart';
import '../models/models.dart';

/// Earliest selectable year in the transaction date picker.
const _minPickerYear = 2000;

/// Number of years ahead of the current year allowed in the transaction date picker.
const _maxPickerYearOffset = 5;

/// Default exchange rate string shown when source wallet currency differs from the ledger base currency.
const _defaultExchangeRateText = '1';

/// Maximum number of text lines for the optional transaction note field.
const _noteMaxLines = 3;

/// Minimum number of text lines for the optional transaction note field.
const _noteMinLines = 1;

/// Minimum number of wallets required to create a transfer transaction.
const _minTransferWallets = 2;

/// Separator placed between a parent category name and its subcategory name.
const _subcategorySeparator = ' · ';

/// Opens a modal dialog for creating or editing a transaction and returns a validated [TransactionFormResult], or `null`.
///
/// When [initialTransaction] is provided, the dialog opens in edit mode with existing values prefilled
/// and the ledger selector locked.
Future<TransactionFormResult?> showTransactionFormDialog(BuildContext context, {Transaction? initialTransaction}) {
  final bloc = context.read<LedgerBloc>();
  if (bloc.state.ledgers.isEmpty && !bloc.state.isLoading) {
    bloc.add(const LedgerEvent.started());
  }

  return showDialog<TransactionFormResult>(
    context: context,
    builder: (_) => BlocProvider<LedgerBloc>.value(
      value: bloc,
      child: _TransactionFormDialog(initialTransaction: initialTransaction),
    ),
  );
}

/// Stateful modal form for recording or editing an expense, income, or transfer transaction.
class _TransactionFormDialog extends StatefulWidget {
  /// Creates the transaction form dialog.
  const _TransactionFormDialog({this.initialTransaction});

  /// Existing transaction to edit, or `null` when creating a new transaction.
  final Transaction? initialTransaction;

  @override
  State<_TransactionFormDialog> createState() => _TransactionFormDialogState();
}

/// State owning form controllers, selected entities, dates, and inline validation for [_TransactionFormDialog].
class _TransactionFormDialogState extends State<_TransactionFormDialog> {
  /// Controller owning the source transaction amount input.
  late final TextEditingController _amountController;

  /// Controller owning the destination received amount input for cross-currency transfers.
  late final TextEditingController _destinationAmountController;

  /// Controller owning the exchange rate input when source currency differs from ledger base currency.
  late final TextEditingController _exchangeRateController;

  /// Controller owning the optional human-readable transaction description input.
  late final TextEditingController _descriptionController;

  /// Controller owning the optional transaction note input.
  late final TextEditingController _noteController;

  /// Ledger ID selected locally inside the dialog (especially when the main view is in all-ledgers mode).
  String? _selectedLedgerId;

  /// Selected transaction direction.
  TransactionType _selectedType = TransactionType.expense;

  /// Selected source wallet ID (resolved against available wallets in build).
  String? _selectedWalletId;

  /// Selected destination wallet ID for transfers (resolved against available wallets in build).
  String? _selectedDestinationWalletId;

  /// Selected category ID for expense/income transactions (resolved against available categories in build).
  String? _selectedCategoryId;

  /// Cash-basis transaction date.
  late DateTime _transactedAt;

  /// Accrual-basis incurred date.
  late DateTime _incurredAt;

  /// Whether the user has manually changed [_incurredAt] independently of [_transactedAt].
  bool _incurredCustomized = false;

  /// Inline validation error for the source amount field.
  String? _amountError;

  /// Inline validation error for the destination amount field.
  String? _destinationAmountError;

  /// Inline validation error for the exchange rate field.
  String? _exchangeRateError;

  /// Inline validation error for the destination wallet field.
  String? _destinationWalletError;

  /// Inline validation error for the description field.
  String? _descriptionError;

  /// Whether the dialog is editing an existing transaction.
  bool get _isEditing => widget.initialTransaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialTransaction;
    if (existing != null) {
      _selectedLedgerId = existing.ledgerId;
      _selectedType = existing.type;
      _selectedWalletId = existing.walletId;
      _selectedDestinationWalletId = existing.destinationWalletId;
      _selectedCategoryId = existing.categoryId;
      _transactedAt = existing.transactedAt.toLocal();
      _incurredAt = existing.incurredAt.toLocal();
      _incurredCustomized = _incurredAt != _transactedAt;
      _amountController = TextEditingController(
        text: formatMinorAmountForInput(existing.amountMinor, existing.currencyCode),
      );
      final destAmount = existing.destinationAmountMinor;
      final destCurrency = existing.destinationCurrencyCode;
      _destinationAmountController = TextEditingController(
        text: destAmount != null && destCurrency != null ? formatMinorAmountForInput(destAmount, destCurrency) : '',
      );
      _exchangeRateController = TextEditingController(text: _formatExchangeRateInput(existing.exchangeRate));
      _descriptionController = TextEditingController(text: existing.description ?? '');
      _noteController = TextEditingController(text: existing.note ?? '');
    } else {
      final now = DateTime.now();
      _transactedAt = now;
      _incurredAt = now;
      _amountController = TextEditingController();
      _destinationAmountController = TextEditingController();
      _exchangeRateController = TextEditingController(text: _defaultExchangeRateText);
      _descriptionController = TextEditingController();
      _noteController = TextEditingController();
    }
  }

  /// Formats a numeric [rate] for prefilling the exchange rate text field without unnecessary trailing `.0`.
  String _formatExchangeRateInput(double rate) {
    if (rate == rate.roundToDouble()) {
      return rate.toInt().toString();
    }
    return rate.toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _destinationAmountController.dispose();
    _exchangeRateController.dispose();
    _descriptionController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Resolves the ledger targeted by the dialog from [ledgers] and [fallbackLedger].
  Ledger? _resolveLedger(List<Ledger> ledgers, Ledger? fallbackLedger) {
    if (ledgers.isEmpty) return null;
    if (_selectedLedgerId != null) {
      for (final ledger in ledgers) {
        if (ledger.id == _selectedLedgerId) return ledger;
      }
    }
    return fallbackLedger ?? ledgers.first;
  }

  /// Resolves the effective source wallet from [wallets], preferring [_selectedWalletId] when still present.
  Wallet? _resolveSourceWallet(List<Wallet> wallets) {
    if (wallets.isEmpty) return null;
    for (final wallet in wallets) {
      if (wallet.id == _selectedWalletId) return wallet;
    }
    return wallets.first;
  }

  /// Resolves eligible destination wallets excluding [sourceWalletId].
  List<Wallet> _destinationWalletOptions(List<Wallet> wallets, String? sourceWalletId) {
    return wallets.where((wallet) => wallet.id != sourceWalletId).toList(growable: false);
  }

  /// Resolves the effective destination wallet from [options].
  Wallet? _resolveDestinationWallet(List<Wallet> options) {
    if (options.isEmpty) return null;
    for (final wallet in options) {
      if (wallet.id == _selectedDestinationWalletId) return wallet;
    }
    return options.first;
  }

  /// Returns active categories matching [_selectedType] ordered with children beneath their parents.
  List<({Category category, String displayName})> _categoryOptions(List<Category> categories) {
    if (_selectedType == TransactionType.transfer) return const [];
    final targetType = _selectedType == TransactionType.income ? CategoryType.income : CategoryType.expense;
    final matching = categories.where((category) => category.type == targetType).toList(growable: false);
    final byId = {for (final category in matching) category.id: category};
    final roots = matching.where((category) => category.parentId == null || !byId.containsKey(category.parentId));
    final result = <({Category category, String displayName})>[];

    for (final root in roots) {
      result.add((category: root, displayName: root.name));
      for (final child in matching.where((category) => category.parentId == root.id)) {
        result.add((category: child, displayName: '${root.name}$_subcategorySeparator${child.name}'));
      }
    }
    return result;
  }

  /// Resolves the effective category ID from [options].
  String? _resolveCategoryId(List<({Category category, String displayName})> options) {
    if (options.isEmpty) return null;
    for (final option in options) {
      if (option.category.id == _selectedCategoryId) return option.category.id;
    }
    return options.first.category.id;
  }

  /// Opens the Material date picker and updates either transacted or incurred date while keeping local time-of-day.
  Future<void> _pickDate({required bool isTransacted}) async {
    final initial = isTransacted ? _transactedAt : _incurredAt;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(_minPickerYear),
      lastDate: DateTime(now.year + _maxPickerYearOffset, DateTime.december, 31),
    );
    if (picked == null || !mounted) return;

    final updated = DateTime(picked.year, picked.month, picked.day, initial.hour, initial.minute, initial.second);
    setState(() {
      if (isTransacted) {
        _transactedAt = updated;
        if (!_incurredCustomized) {
          _incurredAt = updated;
        }
      } else {
        _incurredAt = updated;
        _incurredCustomized = true;
      }
    });
  }

  /// Validates the current draft and pops a [TransactionFormResult] when valid.
  void _submit({
    required Ledger? ledger,
    required Wallet? sourceWallet,
    required Wallet? destinationWallet,
    required String? categoryId,
  }) {
    if (ledger == null || sourceWallet == null) return;

    final l10n = context.l10n;
    final draft = TransactionFormDraft(
      ledgerId: ledger.id,
      ledgerBaseCurrencyCode: ledger.baseCurrencyCode,
      type: _selectedType,
      amountInput: _amountController.text,
      transactedAt: _transactedAt,
      incurredAt: _incurredAt,
      walletId: sourceWallet.id,
      walletCurrencyCode: sourceWallet.currencyCode,
      categoryId: categoryId,
      destinationWalletId: destinationWallet?.id,
      destinationWalletCurrencyCode: destinationWallet?.currencyCode,
      destinationAmountInput: _destinationAmountController.text,
      exchangeRateInput: _exchangeRateController.text,
      description: _descriptionController.text,
      note: _noteController.text,
    );

    String? amountError;
    String? destinationAmountError;
    String? exchangeRateError;
    String? destinationWalletError;
    String? descriptionError;

    if (draft.parsedAmountMinor == null) {
      amountError = l10n.ledger_form_error_invalidAmount;
    }
    if (draft.isDescriptionTooLong) {
      descriptionError = l10n.ledger_form_descriptionTooLong;
    }
    if (draft.requiresExchangeRate && draft.parsedExchangeRate == null) {
      exchangeRateError = l10n.ledger_form_error_invalidExchangeRate;
    }
    if (_selectedType == TransactionType.transfer) {
      if (draft.isSameTransferWallet || destinationWallet == null) {
        destinationWalletError = l10n.ledger_form_error_sameWallet;
      }
      if (draft.requiresDestinationAmount && draft.parsedDestinationAmountMinor == null) {
        destinationAmountError = l10n.ledger_form_error_invalidAmount;
      }
    }

    final result = draft.toResult();
    if (result == null ||
        amountError != null ||
        destinationAmountError != null ||
        exchangeRateError != null ||
        destinationWalletError != null ||
        descriptionError != null) {
      setState(() {
        _amountError = amountError;
        _destinationAmountError = destinationAmountError;
        _exchangeRateError = exchangeRateError;
        _destinationWalletError = destinationWalletError;
        _descriptionError = descriptionError;
      });
      return;
    }

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final dateFormat = DateFormat(l10n.settings_shortDate);

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({
        List<Ledger> ledgers,
        Ledger? selectedLedger,
        bool showAllLedgers,
        List<Wallet> wallets,
        List<Category> categories,
        bool isBusy,
      })
    >(
      selector: (state) => (
        ledgers: state.ledgers,
        selectedLedger: state.selectedLedger,
        showAllLedgers: state.showAllLedgers,
        wallets: state.wallets,
        categories: state.categories,
        isBusy:
            state.isLoading &&
            (state.activeOperation == LedgerOperation.load ||
                state.activeOperation == LedgerOperation.selectLedger ||
                state.activeOperation == LedgerOperation.refresh),
      ),
      builder: (context, view) {
        final ledger = _resolveLedger(view.ledgers, view.selectedLedger);
        final availableWallets = view.wallets;
        final ledgerCategories = ledger == null
            ? const <Category>[]
            : view.categories.where((category) => category.ledgerId == ledger.id).toList(growable: false);
        final sourceWallet = _resolveSourceWallet(availableWallets);
        final destinationOptions = _destinationWalletOptions(availableWallets, sourceWallet?.id);
        final destinationWallet = _selectedType == TransactionType.transfer
            ? _resolveDestinationWallet(destinationOptions)
            : null;
        final categoryOptions = _categoryOptions(ledgerCategories);
        final effectiveCategoryId = _resolveCategoryId(categoryOptions);

        final needsExchangeRate =
            ledger != null &&
            sourceWallet != null &&
            sourceWallet.currencyCode.toUpperCase() != ledger.baseCurrencyCode.toUpperCase();
        final needsDestinationAmount =
            _selectedType == TransactionType.transfer &&
            sourceWallet != null &&
            destinationWallet != null &&
            sourceWallet.currencyCode.toUpperCase() != destinationWallet.currencyCode.toUpperCase();

        final canSubmit =
            !view.isBusy &&
            ledger != null &&
            sourceWallet != null &&
            (_selectedType == TransactionType.transfer ? destinationWallet != null : effectiveCategoryId != null);

        return AlertDialog(
          title: Text(_isEditing ? l10n.ledger_editTitle : l10n.ledger_createTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
            child: view.isBusy && view.ledgers.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (view.ledgers.isNotEmpty && ledger != null) ...[
                          DropdownMenu<String>(
                            key: Key(AppKeys.ledger.formLedgerField),
                            initialSelection: ledger.id,
                            expandedInsets: EdgeInsets.zero,
                            menuHeight: AppSize.dropdownMenuMaxHeight,
                            requestFocusOnTap: false,
                            enableFilter: false,
                            enableSearch: false,
                            enabled: !view.isBusy && !_isEditing,
                            label: Text(l10n.ledger_form_ledgerLabel),
                            helperText: _isEditing ? l10n.ledger_form_ledgerLockedHint : null,
                            inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                            dropdownMenuEntries: [
                              for (final item in view.ledgers)
                                DropdownMenuEntry<String>(value: item.id, label: item.name),
                            ],
                            onSelected: _isEditing
                                ? null
                                : (value) {
                                    if (value == null || value == ledger.id) return;
                                    setState(() {
                                      _selectedLedgerId = value;
                                      _selectedCategoryId = null;
                                    });
                                    if (!view.showAllLedgers) {
                                      context.read<LedgerBloc>().add(LedgerEvent.ledgerSelected(value));
                                    }
                                  },
                          ),
                          AppGaps.contentBlock,
                        ],
                        Text(
                          l10n.ledger_form_typeLabel,
                          style: context.textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        AppGaps.items,
                        SegmentedButton<TransactionType>(
                          key: Key(AppKeys.ledger.formTypeField),
                          showSelectedIcon: false,
                          segments: [
                            for (final type in const [
                              TransactionType.expense,
                              TransactionType.income,
                              TransactionType.transfer,
                            ])
                              ButtonSegment<TransactionType>(value: type, label: Text(l10n.transactionTypeLabel(type))),
                          ],
                          selected: <TransactionType>{_selectedType},
                          onSelectionChanged: view.isBusy
                              ? null
                              : (selection) {
                                  if (selection.isEmpty) return;
                                  final nextType = selection.first;
                                  if (nextType == _selectedType) return;
                                  setState(() {
                                    _selectedType = nextType;
                                    _selectedCategoryId = null;
                                    _destinationAmountError = null;
                                    _destinationWalletError = null;
                                  });
                                },
                        ),
                        AppGaps.contentBlock,
                        TextField(
                          key: Key(AppKeys.ledger.formAmountField),
                          controller: _amountController,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          textInputAction: TextInputAction.next,
                          onChanged: (_) {
                            if (_amountError != null) {
                              setState(() => _amountError = null);
                            }
                          },
                          decoration: InputDecoration(
                            labelText: l10n.ledger_form_amountLabel,
                            hintText: l10n.ledger_form_amountHint,
                            suffixText: sourceWallet?.currencyCode,
                            errorText: _amountError,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        AppGaps.contentBlock,
                        TextField(
                          key: Key(AppKeys.ledger.formDescriptionField),
                          controller: _descriptionController,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) {
                            if (_descriptionError != null) {
                              setState(() => _descriptionError = null);
                            }
                          },
                          decoration: InputDecoration(
                            labelText: l10n.ledger_form_descriptionLabel,
                            hintText: l10n.ledger_form_descriptionHint,
                            errorText: _descriptionError,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        AppGaps.contentBlock,
                        if (availableWallets.isEmpty)
                          Text(
                            l10n.ledger_form_noWallets,
                            style: context.textTheme.bodySmall?.copyWith(color: colors.error),
                          )
                        else
                          KeyedSubtree(
                            key: Key(AppKeys.ledger.formWalletField),
                            child: DropdownMenu<String>(
                              key: ValueKey((sourceWallet?.id, availableWallets.length)),
                              initialSelection: sourceWallet?.id,
                              expandedInsets: EdgeInsets.zero,
                              menuHeight: AppSize.dropdownMenuMaxHeight,
                              requestFocusOnTap: false,
                              enableFilter: false,
                              enableSearch: false,
                              enabled: !view.isBusy,
                              label: Text(
                                _selectedType == TransactionType.transfer
                                    ? l10n.ledger_form_sourceWalletLabel
                                    : l10n.ledger_form_walletLabel,
                              ),
                              inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                              dropdownMenuEntries: [
                                for (final wallet in availableWallets)
                                  DropdownMenuEntry<String>(
                                    value: wallet.id,
                                    label: '${wallet.name} (${wallet.currencyCode})',
                                  ),
                              ],
                              onSelected: (value) {
                                if (value == null || value == sourceWallet?.id) return;
                                setState(() {
                                  _selectedWalletId = value;
                                  if (_selectedDestinationWalletId == value) {
                                    _selectedDestinationWalletId = null;
                                  }
                                  _destinationWalletError = null;
                                });
                              },
                            ),
                          ),
                        if (_selectedType == TransactionType.transfer) ...[
                          AppGaps.contentBlock,
                          if (availableWallets.length < _minTransferWallets)
                            Text(
                              l10n.ledger_form_needTwoWallets,
                              style: context.textTheme.bodySmall?.copyWith(color: colors.error),
                            )
                          else
                            KeyedSubtree(
                              key: Key(AppKeys.ledger.formDestinationWalletField),
                              child: DropdownMenu<String>(
                                key: ValueKey((
                                  ledger?.id,
                                  sourceWallet?.id,
                                  destinationWallet?.id,
                                  destinationOptions.length,
                                )),
                                initialSelection: destinationWallet?.id,
                                expandedInsets: EdgeInsets.zero,
                                menuHeight: AppSize.dropdownMenuMaxHeight,
                                requestFocusOnTap: false,
                                enableFilter: false,
                                enableSearch: false,
                                enabled: !view.isBusy,
                                label: Text(l10n.ledger_form_destinationWalletLabel),
                                errorText: _destinationWalletError,
                                inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                                dropdownMenuEntries: [
                                  for (final wallet in destinationOptions)
                                    DropdownMenuEntry<String>(
                                      value: wallet.id,
                                      label: '${wallet.name} (${wallet.currencyCode})',
                                    ),
                                ],
                                onSelected: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _selectedDestinationWalletId = value;
                                    _destinationWalletError = null;
                                  });
                                },
                              ),
                            ),
                          if (needsDestinationAmount) ...[
                            AppGaps.contentBlock,
                            TextField(
                              key: Key(AppKeys.ledger.formDestinationAmountField),
                              controller: _destinationAmountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.next,
                              onChanged: (_) {
                                if (_destinationAmountError != null) {
                                  setState(() => _destinationAmountError = null);
                                }
                              },
                              decoration: InputDecoration(
                                labelText: l10n.ledger_form_destinationAmountLabel,
                                hintText: l10n.ledger_form_amountHint,
                                suffixText: destinationWallet.currencyCode,
                                errorText: _destinationAmountError,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ] else ...[
                          AppGaps.contentBlock,
                          if (categoryOptions.isEmpty)
                            Text(
                              l10n.ledger_form_noCategories,
                              style: context.textTheme.bodySmall?.copyWith(color: colors.error),
                            )
                          else
                            KeyedSubtree(
                              key: Key(AppKeys.ledger.formCategoryField),
                              child: DropdownMenu<String>(
                                key: ValueKey((ledger?.id, _selectedType, effectiveCategoryId, categoryOptions.length)),
                                initialSelection: effectiveCategoryId,
                                expandedInsets: EdgeInsets.zero,
                                menuHeight: AppSize.dropdownMenuMaxHeight,
                                requestFocusOnTap: false,
                                enableFilter: false,
                                enableSearch: false,
                                enabled: !view.isBusy,
                                label: Text(l10n.ledger_form_categoryLabel),
                                inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                                dropdownMenuEntries: [
                                  for (final option in categoryOptions)
                                    DropdownMenuEntry<String>(value: option.category.id, label: option.displayName),
                                ],
                                onSelected: (value) {
                                  if (value == null) return;
                                  setState(() => _selectedCategoryId = value);
                                },
                              ),
                            ),
                        ],
                        if (needsExchangeRate) ...[
                          AppGaps.contentBlock,
                          TextField(
                            key: Key(AppKeys.ledger.formExchangeRateField),
                            controller: _exchangeRateController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            onChanged: (_) {
                              if (_exchangeRateError != null) {
                                setState(() => _exchangeRateError = null);
                              }
                            },
                            decoration: InputDecoration(
                              labelText: l10n.ledger_form_exchangeRateLabel(
                                sourceWallet.currencyCode,
                                ledger.baseCurrencyCode,
                              ),
                              errorText: _exchangeRateError,
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ],
                        AppGaps.contentBlock,
                        Row(
                          children: [
                            Expanded(
                              child: _DateFieldButton(
                                key: Key(AppKeys.ledger.formTransactedDateField),
                                label: l10n.ledger_form_transactedDateLabel,
                                formattedDate: dateFormat.format(_transactedAt),
                                onPressed: view.isBusy ? null : () => _pickDate(isTransacted: true),
                              ),
                            ),
                            if (_selectedType != TransactionType.transfer) ...[
                              AppGaps.inlineControl,
                              Expanded(
                                child: _DateFieldButton(
                                  key: Key(AppKeys.ledger.formIncurredDateField),
                                  label: l10n.ledger_form_incurredDateLabel,
                                  formattedDate: dateFormat.format(_incurredAt),
                                  onPressed: view.isBusy ? null : () => _pickDate(isTransacted: false),
                                ),
                              ),
                            ],
                          ],
                        ),
                        AppGaps.contentBlock,
                        TextField(
                          key: Key(AppKeys.ledger.formNoteField),
                          controller: _noteController,
                          minLines: _noteMinLines,
                          maxLines: _noteMaxLines,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (canSubmit) {
                              _submit(
                                ledger: ledger,
                                sourceWallet: sourceWallet,
                                destinationWallet: destinationWallet,
                                categoryId: effectiveCategoryId,
                              );
                            }
                          },
                          decoration: InputDecoration(
                            labelText: l10n.ledger_form_noteLabel,
                            hintText: l10n.ledger_form_noteHint,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          actions: [
            AppButton(
              key: Key(AppKeys.ledger.formCancelButton),
              variant: AppButtonVariant.tertiary,
              label: l10n.common_cancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(
              key: Key(AppKeys.ledger.formSubmitButton),
              variant: AppButtonVariant.primary,
              label: _isEditing ? l10n.ledger_editSubmit : l10n.ledger_createSubmit,
              isLoading: view.isBusy,
              onPressed: canSubmit
                  ? () => _submit(
                      ledger: ledger,
                      sourceWallet: sourceWallet,
                      destinationWallet: destinationWallet,
                      categoryId: effectiveCategoryId,
                    )
                  : null,
            ),
          ],
        );
      },
    );
  }
}

/// Outlined date-picker field styled consistently with [TextField] and [DropdownMenu].
class _DateFieldButton extends StatelessWidget {
  /// Creates a date-picker trigger displaying [label] and [formattedDate].
  const _DateFieldButton({required this.label, required this.formattedDate, required this.onPressed, super.key});

  /// Field label displayed above the formatted date.
  final String label;

  /// Localized formatted date value.
  final String formattedDate;

  /// Callback opening the date picker.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return InkWell(
      borderRadius: AppCorner.compactControl,
      onTap: onPressed,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: Icon(LucideIcons.calendar, size: AppSize.smallIconSize, color: colors.onSurfaceVariant),
        ),
        child: Text(formattedDate, style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurface)),
      ),
    );
  }
}
