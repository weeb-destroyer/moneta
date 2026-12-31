import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../../widgets/widgets.dart';
import '../../ledger/bloc/ledger_bloc.dart';
import '../../ledger/models/models.dart';
import '../../workspace_settings/models/models.dart';
import '../bloc/loans_bloc.dart';
import '../models/models.dart';

/// Maximum number of lines shown in the optional note input field.
const _noteMaxLines = 2;

/// Opens a modal dialog for creating a new debt or editing metadata on an existing [debt].
Future<DebtFormResult?> showDebtFormDialog(BuildContext context, {required DebtFormMode mode, Debt? debt}) {
  final bloc = context.read<LoansBloc>();
  List<Transaction> existingTransactions;
  try {
    existingTransactions = context.read<LedgerBloc>().state.transactions;
  } on ProviderNotFoundException {
    existingTransactions = const <Transaction>[];
  }
  return showDialog<DebtFormResult>(
    context: context,
    builder: (_) => BlocProvider<LoansBloc>.value(
      value: bloc,
      child: _DebtFormDialog(mode: mode, debt: debt, existingTransactions: existingTransactions),
    ),
  );
}

/// Stateful modal form for creating or editing a debt.
class _DebtFormDialog extends StatefulWidget {
  /// Creates the debt form dialog.
  const _DebtFormDialog({required this.mode, this.debt, this.existingTransactions = const <Transaction>[]});

  /// Form operation mode (`create` or `edit`).
  final DebtFormMode mode;

  /// Existing debt being edited, or `null` when creating.
  final Debt? debt;

  /// Existing ledger transactions used to order newly created debt transactions after earlier entries on the same day.
  final List<Transaction> existingTransactions;

  @override
  State<_DebtFormDialog> createState() => _DebtFormDialogState();
}

/// State managing controllers, inline contact creation, date pickers, and validation for [_DebtFormDialog].
class _DebtFormDialogState extends State<_DebtFormDialog> {
  /// Title text controller.
  late final TextEditingController _titleController;

  /// Principal amount text controller.
  late final TextEditingController _amountController;

  /// Note text controller.
  late final TextEditingController _noteController;

  /// Inline new-contact name text controller.
  final _newContactController = TextEditingController();

  /// Whether the inline contact-creation row is expanded.
  bool _isAddingContact = false;

  /// Tracks contact count so a newly created contact is auto-selected.
  int _lastContactCount = 0;

  /// Selected contact identifier.
  String? _selectedContactId;

  /// Selected debt direction.
  late DebtDirection _selectedDirection;

  /// Whether creating the debt should record a wallet transaction.
  bool _recordTransaction = true;

  /// Selected ledger identifier when [_recordTransaction] is `true`.
  String? _selectedLedgerId;

  /// Selected wallet identifier when [_recordTransaction] is `true`.
  String? _selectedWalletId;

  /// Selected currency code for legacy debts when [_recordTransaction] is `false`.
  String _selectedCurrencyCode = 'VND';

  /// Selected origination date.
  late DateTime _issuedAt;

  /// Optional expected due date.
  DateTime? _dueAt;

  /// Inline validation errors.
  String? _contactError;
  String? _titleError;
  String? _amountError;

  /// Whether this dialog edits an existing debt.
  bool get _isEditing => widget.mode == DebtFormMode.edit;

  @override
  void initState() {
    super.initState();
    final state = context.read<LoansBloc>().state;
    final debt = widget.debt;
    _lastContactCount = state.contacts.length;

    _titleController = TextEditingController(text: debt?.title ?? '');
    _amountController = TextEditingController(
      text: debt != null ? formatMinorAmountForInput(debt.principalMinor, debt.currencyCode) : '',
    );
    _noteController = TextEditingController(text: debt?.note ?? '');

    _selectedContactId = debt?.contactId ?? (state.contacts.isNotEmpty ? state.contacts.first.id : null);
    _selectedDirection = debt?.direction ?? DebtDirection.receivable;
    _selectedLedgerId = state.ledgers.isNotEmpty ? state.ledgers.first.id : null;
    _selectedWalletId = state.wallets.isNotEmpty ? state.wallets.first.id : null;
    _selectedCurrencyCode =
        debt?.currencyCode ?? (state.ledgers.isNotEmpty ? state.ledgers.first.baseCurrencyCode : 'VND');
    _issuedAt = debt?.issuedAt ?? DateTime.now();
    _dueAt = debt?.dueAt;
    _recordTransaction = debt == null;
  }

  /// Resolves [pickedDate] using [LedgerDayGroup.resolveTimestampForDate] so the debt transaction
  /// sorts after existing transactions on the same day, matching regular transaction creation.
  DateTime _resolveIssuedTimestamp(DateTime pickedDate) => LedgerDayGroup.resolveTimestampForDate(
    pickedDate: pickedDate,
    existingTransactions: widget.existingTransactions,
    dateBasis: TransactionDateBasis.transactedAt,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _newContactController.dispose();
    super.dispose();
  }

  /// Picks a date starting from [initialDate].
  Future<DateTime?> _pickDate(BuildContext context, DateTime initialDate) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 20),
      lastDate: DateTime(now.year + 20),
    );
  }

  /// Dispatches inline contact creation when the user saves a new contact name.
  void _saveInlineContact() {
    final name = _newContactController.text.trim();
    if (name.isEmpty) return;
    context.read<LoansBloc>().add(LoansEvent.contactCreated(name: name));
  }

  /// Validates the draft and pops a [DebtFormResult] when valid.
  void _submit(LoansState state) {
    final l10n = context.l10n;
    if (_isEditing) {
      final debt = widget.debt!;
      final trimmedTitle = _titleController.text.trim();
      if (trimmedTitle.isEmpty) {
        setState(() => _titleError = l10n.common_error_required);
        return;
      }
      if (trimmedTitle.length > 150) {
        setState(() => _titleError = l10n.loans_form_titleTooLong);
        return;
      }
      Navigator.of(context).pop(
        DebtFormResult(
          contactId: debt.contactId,
          direction: debt.direction,
          title: trimmedTitle,
          currencyCode: debt.currencyCode,
          principalMinor: debt.principalMinor,
          issuedAt: debt.issuedAt,
          dueAt: _dueAt,
          recordTransaction: false,
          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        ),
      );
      return;
    }

    final effectiveContactId = _selectedContactId ?? (state.contacts.isNotEmpty ? state.contacts.first.id : null);
    final effectiveWallet = _resolveWallet(state.wallets);
    final effectiveLedgerId = _selectedLedgerId ?? (state.ledgers.isNotEmpty ? state.ledgers.first.id : null);
    final effectiveRecordTransaction = _recordTransaction && effectiveLedgerId != null && effectiveWallet != null;
    final currencyCode = effectiveRecordTransaction ? effectiveWallet.currencyCode : _selectedCurrencyCode;
    final parsedAmount = parseAmountToMinor(_amountController.text, currencyCode);

    final draft = DebtFormDraft(
      contactId: effectiveContactId,
      direction: _selectedDirection,
      title: _titleController.text,
      currencyCode: currencyCode,
      principalMinor: parsedAmount,
      issuedAt: _issuedAt,
      dueAt: _dueAt,
      recordTransaction: effectiveRecordTransaction,
      ledgerId: effectiveLedgerId,
      walletId: effectiveWallet?.id,
      note: _noteController.text,
    );

    String? contactErr;
    String? titleErr;
    String? amountErr;
    if (draft.contactId == null) contactErr = l10n.common_error_required;
    if (draft.isTitleEmpty) {
      titleErr = l10n.common_error_required;
    } else if (draft.isTitleTooLong) {
      titleErr = l10n.loans_form_titleTooLong;
    }
    if (draft.isAmountInvalid) amountErr = l10n.loans_form_amountInvalid;

    if (contactErr != null || titleErr != null || amountErr != null) {
      setState(() {
        _contactError = contactErr;
        _titleError = titleErr;
        _amountError = amountErr;
      });
      return;
    }

    Navigator.of(context).pop(
      DebtFormResult(
        contactId: draft.contactId!,
        direction: draft.direction,
        title: draft.normalizedTitle,
        currencyCode: draft.normalizedCurrency,
        principalMinor: draft.principalMinor!,
        issuedAt: _resolveIssuedTimestamp(draft.issuedAt),
        dueAt: draft.dueAt,
        recordTransaction: draft.recordTransaction,
        ledgerId: draft.recordTransaction ? draft.ledgerId : null,
        walletId: draft.recordTransaction ? draft.walletId : null,
        note: draft.normalizedNote,
      ),
    );
  }

  /// Resolves the currently selected wallet or falls back to the first wallet.
  Wallet? _resolveWallet(List<Wallet> wallets) {
    if (wallets.isEmpty) return null;
    for (final wallet in wallets) {
      if (wallet.id == _selectedWalletId) return wallet;
    }
    return wallets.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final dateFormat = DateFormat(l10n.settings_shortDate);

    return BlocConsumer<LoansBloc, LoansState>(
      listenWhen: (previous, current) =>
          previous.activeOperation == LoansOperation.createContact &&
          previous.isLoading &&
          current.isSuccess &&
          current.contacts.length > previous.contacts.length,
      listener: (context, state) {
        final newest = state.contacts.firstWhere(
          (contact) => contact.name.toLowerCase() == _newContactController.text.trim().toLowerCase(),
          orElse: () => state.contacts.last,
        );
        setState(() {
          _selectedContactId = newest.id;
          _contactError = null;
          _isAddingContact = false;
          _newContactController.clear();
          _lastContactCount = state.contacts.length;
        });
      },
      builder: (context, state) {
        final isCreatingContact = state.isLoading && state.activeOperation == LoansOperation.createContact;
        final canRecordWallet = state.ledgers.isNotEmpty && state.wallets.isNotEmpty;
        final wallet = _resolveWallet(state.wallets);
        final activeCurrency = (_recordTransaction && wallet != null) ? wallet.currencyCode : _selectedCurrencyCode;
        final currencyOptions = LedgerFormDraft.availableCurrencies(activeCurrency);
        final effectiveContactId = _selectedContactId ?? (state.contacts.isNotEmpty ? state.contacts.first.id : null);
        if (state.contacts.length != _lastContactCount && !_isAddingContact) {
          _lastContactCount = state.contacts.length;
        }

        return AlertDialog(
          title: Text(_isEditing ? l10n.loans_form_editTitle : l10n.loans_form_createTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_isEditing) ...[
                    Text(
                      l10n.loans_form_directionLabel,
                      style: context.textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    AppGaps.items,
                    SegmentedButton<DebtDirection>(
                      key: Key(AppKeys.loans.formDirectionField),
                      showSelectedIcon: false,
                      segments: [
                        for (final direction in DebtDirection.values)
                          ButtonSegment<DebtDirection>(
                            value: direction,
                            label: Text(l10n.debtDirectionLabel(direction)),
                          ),
                      ],
                      selected: <DebtDirection>{_selectedDirection},
                      onSelectionChanged: (selection) {
                        if (selection.isEmpty) return;
                        setState(() => _selectedDirection = selection.first);
                      },
                    ),
                    AppGaps.contentBlock,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: KeyedSubtree(
                            key: Key(AppKeys.loans.formContactField),
                            child: DropdownMenu<String>(
                              key: ValueKey((effectiveContactId, state.contacts.length)),
                              initialSelection: effectiveContactId,
                              expandedInsets: EdgeInsets.zero,
                              menuHeight: AppSize.dropdownMenuMaxHeight,
                              requestFocusOnTap: false,
                              enableFilter: false,
                              enableSearch: false,
                              enabled: state.contacts.isNotEmpty && !isCreatingContact,
                              label: Text(l10n.loans_form_contactLabel),
                              hintText: l10n.loans_form_contactHint,
                              errorText: _contactError,
                              inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                              dropdownMenuEntries: [
                                for (final contact in state.contacts)
                                  DropdownMenuEntry<String>(value: contact.id, label: contact.name),
                              ],
                              onSelected: (value) {
                                if (value == null) return;
                                setState(() {
                                  _selectedContactId = value;
                                  _contactError = null;
                                });
                              },
                            ),
                          ),
                        ),
                        AppGaps.inlineItems,
                        IconButton(
                          key: Key(AppKeys.loans.formAddContactButton),
                          tooltip: l10n.loans_form_addContact,
                          onPressed: isCreatingContact
                              ? null
                              : () => setState(() => _isAddingContact = !_isAddingContact),
                          icon: Icon(
                            _isAddingContact ? LucideIcons.x : LucideIcons.userPlus,
                            size: AppSize.smallIconSize,
                          ),
                        ),
                      ],
                    ),
                    if (_isAddingContact || state.contacts.isEmpty) ...[
                      AppGaps.formField,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              key: Key(AppKeys.loans.formNewContactNameField),
                              controller: _newContactController,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _saveInlineContact(),
                              decoration: InputDecoration(
                                labelText: l10n.loans_form_newContactNameLabel,
                                hintText: l10n.loans_form_newContactNameHint,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                          AppGaps.inlineItems,
                          AppButton(
                            key: Key(AppKeys.loans.formSaveContactButton),
                            size: AppButtonSize.small,
                            variant: AppButtonVariant.secondary,
                            label: l10n.loans_form_saveContact,
                            isLoading: isCreatingContact,
                            onPressed: isCreatingContact ? null : _saveInlineContact,
                          ),
                        ],
                      ),
                    ],
                    AppGaps.contentBlock,
                  ],
                  TextField(
                    key: Key(AppKeys.loans.formTitleField),
                    controller: _titleController,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_titleError != null) setState(() => _titleError = null);
                    },
                    decoration: InputDecoration(
                      labelText: l10n.loans_form_titleLabel,
                      hintText: l10n.loans_form_titleHint,
                      errorText: _titleError,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (!_isEditing) ...[
                    AppGaps.contentBlock,
                    AppAmountField(
                      key: Key(AppKeys.loans.formAmountField),
                      controller: _amountController,
                      currencyCode: activeCurrency,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_amountError != null) setState(() => _amountError = null);
                      },
                      labelText: l10n.loans_form_amountLabel,
                      suffixText: activeCurrency,
                      errorText: _amountError,
                    ),
                    AppGaps.contentBlock,
                    SwitchListTile(
                      key: Key(AppKeys.loans.formRecordWalletSwitch),
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.loans_form_recordWalletLabel, style: context.textTheme.bodyMedium?.semiBold),
                      subtitle: Text(
                        l10n.loans_form_recordWalletSubtitle,
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      value: _recordTransaction && canRecordWallet,
                      onChanged: canRecordWallet ? (value) => setState(() => _recordTransaction = value) : null,
                    ),
                    AppGaps.formField,
                    if (_recordTransaction && canRecordWallet) ...[
                      DropdownMenu<String>(
                        key: Key(AppKeys.loans.formLedgerField),
                        initialSelection: _selectedLedgerId,
                        expandedInsets: EdgeInsets.zero,
                        menuHeight: AppSize.dropdownMenuMaxHeight,
                        requestFocusOnTap: false,
                        enableFilter: false,
                        enableSearch: false,
                        label: Text(l10n.loans_form_ledgerLabel),
                        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                        dropdownMenuEntries: [
                          for (final ledger in state.ledgers)
                            DropdownMenuEntry<String>(value: ledger.id, label: ledger.name),
                        ],
                        onSelected: (value) {
                          if (value != null) setState(() => _selectedLedgerId = value);
                        },
                      ),
                      AppGaps.formField,
                      DropdownMenu<String>(
                        key: Key(AppKeys.loans.formWalletField),
                        initialSelection: wallet?.id,
                        expandedInsets: EdgeInsets.zero,
                        menuHeight: AppSize.dropdownMenuMaxHeight,
                        requestFocusOnTap: false,
                        enableFilter: false,
                        enableSearch: false,
                        label: Text(l10n.loans_form_walletLabel),
                        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                        dropdownMenuEntries: [
                          for (final item in state.wallets)
                            DropdownMenuEntry<String>(value: item.id, label: '${item.name} (${item.currencyCode})'),
                        ],
                        onSelected: (value) {
                          if (value != null) setState(() => _selectedWalletId = value);
                        },
                      ),
                    ] else ...[
                      DropdownMenu<String>(
                        key: Key(AppKeys.loans.formCurrencyField),
                        initialSelection: _selectedCurrencyCode,
                        expandedInsets: EdgeInsets.zero,
                        menuHeight: AppSize.dropdownMenuMaxHeight,
                        requestFocusOnTap: false,
                        enableFilter: false,
                        enableSearch: false,
                        label: Text(l10n.loans_form_currencyLabel),
                        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                        dropdownMenuEntries: [
                          for (final code in currencyOptions) DropdownMenuEntry<String>(value: code, label: code),
                        ],
                        onSelected: (value) {
                          if (value != null) setState(() => _selectedCurrencyCode = value);
                        },
                      ),
                    ],
                    AppGaps.contentBlock,
                    OutlinedButton.icon(
                      key: Key(AppKeys.loans.formIssuedDateField),
                      onPressed: () async {
                        final picked = await _pickDate(context, _issuedAt);
                        if (picked != null && mounted) {
                          setState(() => _issuedAt = _resolveIssuedTimestamp(picked));
                        }
                      },
                      icon: const Icon(LucideIcons.calendar, size: AppSize.smallIconSize),
                      label: Text('${l10n.loans_form_issuedDateLabel}: ${dateFormat.format(_issuedAt)}'),
                    ),
                  ],
                  AppGaps.contentBlock,
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: Key(AppKeys.loans.formDueDateField),
                          onPressed: () async {
                            final picked = await _pickDate(context, _dueAt ?? DateTime.now());
                            if (picked != null && mounted) setState(() => _dueAt = picked);
                          },
                          icon: const Icon(LucideIcons.calendarClock, size: AppSize.smallIconSize),
                          label: Text(
                            _dueAt == null
                                ? l10n.loans_form_dueDateNone
                                : '${l10n.loans_form_dueDateLabel}: ${dateFormat.format(_dueAt!)}',
                          ),
                        ),
                      ),
                      if (_dueAt != null) ...[
                        AppGaps.inlineItems,
                        IconButton(
                          key: Key(AppKeys.loans.formClearDueDateButton),
                          tooltip: l10n.loans_form_dueDateNone,
                          onPressed: () => setState(() => _dueAt = null),
                          icon: const Icon(LucideIcons.x, size: AppSize.smallIconSize),
                        ),
                      ],
                    ],
                  ),
                  AppGaps.contentBlock,
                  TextField(
                    key: Key(AppKeys.loans.formNoteField),
                    controller: _noteController,
                    maxLines: _noteMaxLines,
                    decoration: InputDecoration(
                      labelText: l10n.loans_form_noteLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            AppButton(
              key: Key(AppKeys.loans.formCancelButton),
              variant: AppButtonVariant.tertiary,
              label: l10n.common_cancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(
              key: Key(AppKeys.loans.formSubmitButton),
              variant: AppButtonVariant.primary,
              label: _isEditing ? l10n.loans_form_editSubmit : l10n.loans_form_createSubmit,
              onPressed: isCreatingContact ? null : () => _submit(state),
            ),
          ],
        );
      },
    );
  }
}
