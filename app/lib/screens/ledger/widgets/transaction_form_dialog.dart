import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../constants/constants.dart';
import '../../../extensions/extensions.dart';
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

/// Fixed width for each participant's share amount field inside the split-bill section.
const _splitAmountFieldWidth = 136.0;

/// Hairline border width for the split-bill container card.
const _splitCardBorderWidth = 1.0;

/// Stroke width for the compact progress indicator shown while loading split details.
const _splitLoadingStrokeWidth = 2.0;

/// Target section that requested inline creation of a new contact.
enum _ContactCreateTarget { split, tag }

/// Holds the mutable state and text controller for a single split-bill participant row.
class _SplitParticipantRowState {
  /// Creates a participant row controller bundle.
  _SplitParticipantRowState({this.contactId, this.fallbackContactName, String initialAmount = ''})
    : amountController = TextEditingController(text: initialAmount);

  /// Selected counterparty contact ID, or `null` when unselected.
  String? contactId;

  /// Display name fallback for an existing participant whose contact is archived or not yet loaded.
  String? fallbackContactName;

  /// Text controller owning this participant's share amount input.
  final TextEditingController amountController;

  /// Disposes the underlying text controller.
  void dispose() => amountController.dispose();
}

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

  /// Controller owning the optional event reminder title input.
  late final TextEditingController _reminderTitleController;

  /// Whether an event reminder is currently toggled on for this `expense` transaction.
  bool _hasReminder = false;

  /// Scheduled event reminder date when [_hasReminder] is enabled.
  late DateTime _reminderAt;

  /// Inline validation error for the optional reminder title field.
  String? _reminderTitleError;

  /// Controller owning the inline quick-add contact name input.
  final TextEditingController _newContactController = TextEditingController();

  /// Mutable split-bill participant rows currently shown in the form.
  final List<_SplitParticipantRowState> _splitRows = <_SplitParticipantRowState>[];

  /// Whether bill splitting is currently toggled on.
  bool _isSplit = false;

  /// Whether the edited transaction already had split-bill participants in storage.
  bool _initiallyWasSplit = false;

  /// Whether editing is blocked because at least one linked split-bill debt has settlements.
  bool _isSplitSettledLocked = false;

  /// Whether the dialog is waiting for existing split-bill participants to finish loading.
  bool _waitingForSplitHydration = false;

  /// Whether the inline quick-add contact form is expanded.
  bool _isAddingContact = false;

  /// Controller owning the inline quick-add contact name input in the tag section.
  final TextEditingController _newTagContactController = TextEditingController();

  /// Whether the inline quick-add contact form inside the tag section is expanded.
  bool _isAddingTagContact = false;

  /// Contact IDs currently selected as informational tags for this `expense` or `income` transaction.
  final Set<String> _selectedTagContactIds = <String>{};

  /// Section awaiting auto-assignment of a newly created contact, or `null` when idle.
  _ContactCreateTarget? _pendingContactTarget;

  /// Set of contact IDs snapshot right before creating a contact inline so we can detect the new ID.
  Set<String> _contactIdsBeforeCreate = const <String>{};

  /// Inline validation error for the split-bill section.
  String? _splitError;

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
      _hasReminder = existing.type == TransactionType.expense && existing.reminderAt != null;
      _reminderAt = existing.reminderAt?.toLocal() ?? TransactionFormDraft.addCalendarMonths(_transactedAt, 1);
      _reminderTitleController = TextEditingController(text: existing.reminderTitle ?? '');
      _selectedTagContactIds.addAll(existing.contactIds);
      if (existing.type == TransactionType.expense && existing.groupId != null) {
        _waitingForSplitHydration = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          context.read<LedgerBloc>().add(LedgerEvent.splitParticipantsRequested(existing.id));
        });
      }
    } else {
      final ledgerState = context.read<LedgerBloc>().state;
      final now = DateTime.now();
      final cachedDate = ledgerState.lastTransactedAt?.toLocal();
      final initialDate = cachedDate == null
          ? now
          : LedgerDayGroup.resolveTimestampForDate(
              pickedDate: cachedDate,
              existingTransactions: ledgerState.transactions,
              dateBasis: ledgerState.dateBasis,
              now: now,
            );
      _transactedAt = initialDate;
      _incurredAt = initialDate;
      _amountController = TextEditingController();
      _destinationAmountController = TextEditingController();
      _exchangeRateController = TextEditingController(text: _defaultExchangeRateText);
      _descriptionController = TextEditingController();
      _noteController = TextEditingController();
      _reminderAt = TransactionFormDraft.addCalendarMonths(_transactedAt, 1);
      _reminderTitleController = TextEditingController();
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
    _reminderTitleController.dispose();
    _newContactController.dispose();
    _newTagContactController.dispose();
    for (final row in _splitRows) {
      row.dispose();
    }
    super.dispose();
  }

  /// Hydrates split-bill rows once participants finish loading for the edited expense.
  void _hydrateSplitParticipants(List<SplitExpenseParticipant> participants) {
    final existing = widget.initialTransaction;
    if (existing == null) return;

    for (final row in _splitRows) {
      row.dispose();
    }
    _splitRows.clear();

    if (participants.isNotEmpty) {
      final othersTotal = participants.fold<int>(0, (sum, p) => sum + p.amountMinor);
      final totalMinor = existing.amountMinor + othersTotal;
      final formattedTotal = AmountInputFormatter(
        currencyCode: existing.currencyCode,
      ).formatText(formatMinorAmountForInput(totalMinor, existing.currencyCode));
      _amountController.setTextIfChanged(formattedTotal);
      for (final participant in participants) {
        _splitRows.add(
          _SplitParticipantRowState(
            contactId: participant.contactId,
            fallbackContactName: participant.contactName,
            initialAmount: formatMinorAmountForInput(participant.amountMinor, existing.currencyCode),
          ),
        );
      }
      _initiallyWasSplit = true;
      _isSplit = true;
      _isSplitSettledLocked = participants.any((p) => p.hasSettlements);
    } else {
      _initiallyWasSplit = false;
      _isSplit = false;
      _isSplitSettledLocked = false;
    }
    _waitingForSplitHydration = false;
    _splitError = null;
  }

  /// Returns the first contact ID in [contacts] not already selected in any split row.
  String? _firstUnselectedContactId(List<Contact> contacts) {
    final used = {
      for (final row in _splitRows)
        if (row.contactId != null && row.contactId!.isNotEmpty) row.contactId!,
    };
    for (final contact in contacts) {
      if (!used.contains(contact.id)) return contact.id;
    }
    return null;
  }

  /// Appends a new participant row pre-selecting the next available contact when possible.
  void _addSplitRow(List<Contact> contacts) {
    setState(() {
      _splitRows.add(_SplitParticipantRowState(contactId: _firstUnselectedContactId(contacts)));
      _splitError = null;
    });
  }

  /// Removes and disposes the participant row at [index].
  void _removeSplitRow(int index) {
    setState(() {
      final removed = _splitRows.removeAt(index);
      removed.dispose();
      _splitError = null;
    });
  }

  /// Fills every participant row with an equal share (`total ~/ (count + 1)`), leaving any remainder to the user.
  void _applyEqualSplit(Wallet? sourceWallet) {
    final l10n = context.l10n;
    final currency = sourceWallet?.currencyCode;
    if (currency == null || currency.isEmpty) return;

    final totalMinor = parseAmountToMinor(_amountController.text, currency);
    if (totalMinor == null) {
      setState(() => _splitError = l10n.ledger_form_split_error_totalRequiredForEven);
      return;
    }
    if (_splitRows.isEmpty) {
      setState(() => _splitError = l10n.ledger_form_split_error_emptyParticipants);
      return;
    }

    final equalShareMinor = TransactionFormDraft.computeEqualSplitMinor(
      totalMinor: totalMinor,
      participantCount: _splitRows.length,
    );
    if (equalShareMinor == null) {
      setState(() => _splitError = l10n.ledger_form_split_error_totalRequiredForEven);
      return;
    }

    final rawFormatted = formatMinorAmountForInput(equalShareMinor, currency);
    final formatted = AmountInputFormatter(currencyCode: currency).formatText(rawFormatted);
    setState(() {
      for (final row in _splitRows) {
        row.amountController.setTextIfChanged(formatted);
      }
      _splitError = null;
    });
  }

  /// Dispatches inline contact creation for the name entered in [_newContactController].
  void _saveQuickAddContact(List<Contact> currentContacts, {_ContactCreateTarget target = _ContactCreateTarget.split}) {
    final controller = target == _ContactCreateTarget.tag ? _newTagContactController : _newContactController;
    final name = controller.text.trim();
    if (name.isEmpty) return;
    _contactIdsBeforeCreate = {for (final c in currentContacts) c.id};
    _pendingContactTarget = target;
    context.read<LedgerBloc>().add(LedgerEvent.contactCreated(name: name));
  }

  /// Builds dropdown entries for split row [rowIndex], excluding contacts chosen in other rows.
  List<DropdownMenuEntry<String>> _contactEntriesForRow(int rowIndex, List<Contact> contacts) {
    final usedElsewhere = {
      for (var i = 0; i < _splitRows.length; i++)
        if (i != rowIndex && _splitRows[i].contactId != null && _splitRows[i].contactId!.isNotEmpty)
          _splitRows[i].contactId!,
    };
    final current = _splitRows[rowIndex];
    final entries = <DropdownMenuEntry<String>>[
      for (final contact in contacts)
        if (!usedElsewhere.contains(contact.id)) DropdownMenuEntry<String>(value: contact.id, label: contact.name),
    ];
    final currentId = current.contactId;
    if (currentId != null &&
        currentId.isNotEmpty &&
        !entries.any((entry) => entry.value == currentId) &&
        current.fallbackContactName != null &&
        current.fallbackContactName!.isNotEmpty) {
      entries.add(DropdownMenuEntry<String>(value: currentId, label: current.fallbackContactName!));
    }
    return entries;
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

  /// Resolves the effective source wallet from [wallets], preferring [_selectedWalletId] then [fallbackWalletId].
  Wallet? _resolveSourceWallet(List<Wallet> wallets, {String? fallbackWalletId}) {
    if (wallets.isEmpty) return null;
    final preferredId = _selectedWalletId ?? fallbackWalletId;
    for (final wallet in wallets) {
      if (wallet.id == preferredId) return wallet;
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

  /// Resolves the effective category ID from [options], preferring [_selectedCategoryId] then [fallbackCategoryId].
  String? _resolveCategoryId(List<({Category category, String displayName})> options, {String? fallbackCategoryId}) {
    if (options.isEmpty) return null;
    final preferredId = _selectedCategoryId ?? fallbackCategoryId;
    for (final option in options) {
      if (option.category.id == preferredId) return option.category.id;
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

    final ledgerState = context.read<LedgerBloc>().state;
    setState(() {
      if (isTransacted) {
        _transactedAt = _isEditing
            ? DateTime(picked.year, picked.month, picked.day, initial.hour, initial.minute, initial.second)
            : LedgerDayGroup.resolveTimestampForDate(
                pickedDate: picked,
                existingTransactions: ledgerState.transactions,
                dateBasis: TransactionDateBasis.transactedAt,
                now: now,
              );
        if (!_incurredCustomized) {
          _incurredAt = _isEditing
              ? _transactedAt
              : LedgerDayGroup.resolveTimestampForDate(
                  pickedDate: picked,
                  existingTransactions: ledgerState.transactions,
                  dateBasis: TransactionDateBasis.incurredAt,
                  now: now,
                );
        }
      } else {
        _incurredAt = _isEditing
            ? DateTime(picked.year, picked.month, picked.day, initial.hour, initial.minute, initial.second)
            : LedgerDayGroup.resolveTimestampForDate(
                pickedDate: picked,
                existingTransactions: ledgerState.transactions,
                dateBasis: TransactionDateBasis.incurredAt,
                now: now,
              );
        _incurredCustomized = true;
      }
    });
  }

  /// Opens the Material date picker and updates [_reminderAt] while preserving its local time-of-day.
  Future<void> _pickReminderDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderAt,
      firstDate: DateTime(_minPickerYear),
      lastDate: DateTime(now.year + _maxPickerYearOffset, DateTime.december, 31),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _reminderAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _reminderAt.hour,
        _reminderAt.minute,
        _reminderAt.second,
      );
    });
  }

  /// Validates the current draft and pops a [TransactionFormResult] when valid.
  void _submit({
    required Ledger? ledger,
    required Wallet? sourceWallet,
    required Wallet? destinationWallet,
    required String? categoryId,
    required String? categoryName,
    required bool isLendingMode,
  }) {
    if (ledger == null || sourceWallet == null || _isSplitSettledLocked || _waitingForSplitHydration) return;

    final l10n = context.l10n;
    final draft = TransactionFormDraft(
      ledgerId: ledger.id,
      ledgerBaseCurrencyCode: ledger.baseCurrencyCode,
      type: _selectedType,
      amountInput: _amountController.text,
      transactedAt: _transactedAt,
      incurredAt: isLendingMode ? _transactedAt : _incurredAt,
      walletId: sourceWallet.id,
      walletCurrencyCode: sourceWallet.currencyCode,
      categoryId: categoryId,
      destinationWalletId: destinationWallet?.id,
      destinationWalletCurrencyCode: destinationWallet?.currencyCode,
      destinationAmountInput: _destinationAmountController.text,
      exchangeRateInput: _exchangeRateController.text,
      description: _descriptionController.text,
      note: _noteController.text,
      isSplit: !isLendingMode && _isSplit,
      initiallyWasSplit: _initiallyWasSplit,
      splitRows: isLendingMode
          ? const <TransactionSplitRowDraft>[]
          : [
              for (final row in _splitRows)
                TransactionSplitRowDraft(contactId: row.contactId, amountInput: row.amountController.text),
            ],
      fallbackSplitTitle: categoryName,
      contactIds: isLendingMode
          ? _selectedTagContactIds.take(1).toList(growable: false)
          : _selectedTagContactIds.toList(growable: false),
      hasReminder: !isLendingMode && _hasReminder,
      reminderAt: (!isLendingMode && _hasReminder) ? _reminderAt : null,
      reminderTitle: _reminderTitleController.text,
      createLendingDebt: isLendingMode,
    );

    String? amountError;
    String? destinationAmountError;
    String? exchangeRateError;
    String? destinationWalletError;
    String? descriptionError;
    String? reminderTitleError;
    String? splitError;

    if (draft.parsedAmountMinor == null) {
      amountError = l10n.ledger_form_error_invalidAmount;
    }
    if (draft.isDescriptionTooLong) {
      descriptionError = l10n.ledger_form_descriptionTooLong;
    }
    if (draft.isReminderActive && draft.isReminderTitleTooLong) {
      reminderTitleError = l10n.ledger_form_reminder_titleTooLong;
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
    if (draft.isSplitActive) {
      if (draft.splitRows.isEmpty) {
        splitError = l10n.ledger_form_split_error_emptyParticipants;
      } else if (draft.hasDuplicateSplitContacts) {
        splitError = l10n.ledger_form_split_error_duplicateContact;
      } else if (!draft.hasCompleteSplitRows) {
        splitError = l10n.ledger_form_split_error_invalidShare;
      } else if (draft.parsedAmountMinor != null && (draft.parsedMyShareMinor ?? 0) <= 0) {
        splitError = l10n.ledger_form_split_error_myShareMustBePositive;
      }
    }

    final result = draft.toResult();
    if (result == null ||
        amountError != null ||
        destinationAmountError != null ||
        exchangeRateError != null ||
        destinationWalletError != null ||
        descriptionError != null ||
        reminderTitleError != null ||
        splitError != null) {
      setState(() {
        _amountError = amountError;
        _destinationAmountError = destinationAmountError;
        _exchangeRateError = exchangeRateError;
        _destinationWalletError = destinationWalletError;
        _descriptionError = descriptionError;
        _reminderTitleError = reminderTitleError;
        _splitError = splitError;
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

    return MultiBlocListener(
      listeners: [
        BlocListener<LedgerBloc, LedgerState>(
          listenWhen: (previous, current) =>
              widget.initialTransaction != null &&
              previous.isLoadingSplitParticipants &&
              !current.isLoadingSplitParticipants &&
              current.activeSplitTransactionId == widget.initialTransaction!.id,
          listener: (context, state) {
            if (!state.isFailure) {
              setState(() => _hydrateSplitParticipants(state.activeSplitParticipants));
            } else {
              setState(() => _waitingForSplitHydration = false);
            }
          },
        ),
        BlocListener<LedgerBloc, LedgerState>(
          listenWhen: (previous, current) =>
              _pendingContactTarget != null &&
              previous.isCreatingContact &&
              !current.isCreatingContact &&
              current.isSuccess,
          listener: (context, state) {
            Contact? created;
            for (final contact in state.contacts) {
              if (!_contactIdsBeforeCreate.contains(contact.id)) {
                created = contact;
                break;
              }
            }
            final target = _pendingContactTarget;
            final isLending =
                !_isEditing &&
                _selectedType == TransactionType.expense &&
                _isLendingCategoryId(categoryId: _selectedCategoryId, categories: state.categories);
            setState(() {
              _pendingContactTarget = null;
              if (target == _ContactCreateTarget.tag) {
                _isAddingTagContact = false;
                _newTagContactController.clear();
                if (created != null) {
                  if (isLending) {
                    _selectedTagContactIds
                      ..clear()
                      ..add(created.id);
                  } else {
                    _selectedTagContactIds.add(created.id);
                  }
                }
                return;
              }
              _isAddingContact = false;
              _newContactController.clear();
              if (created != null) {
                var assigned = false;
                for (final row in _splitRows) {
                  if (row.contactId == null || row.contactId!.isEmpty) {
                    row.contactId = created.id;
                    assigned = true;
                    break;
                  }
                }
                if (!assigned) {
                  _splitRows.add(_SplitParticipantRowState(contactId: created.id));
                }
                _splitError = null;
              }
            });
          },
        ),
      ],
      child:
          BlocSelector<
            LedgerBloc,
            LedgerState,
            ({
              List<Ledger> ledgers,
              Ledger? selectedLedger,
              bool showAllLedgers,
              List<Wallet> wallets,
              List<Category> categories,
              List<Contact> contacts,
              Map<String, String> lastCategoryIds,
              String? lastWalletId,
              bool isBusy,
              bool isCreatingContact,
            })
          >(
            selector: (state) => (
              ledgers: state.ledgers,
              selectedLedger: state.selectedLedger,
              showAllLedgers: state.showAllLedgers,
              wallets: state.wallets,
              categories: state.categories,
              contacts: state.contacts,
              lastCategoryIds: state.lastCategoryIds,
              lastWalletId: state.lastWalletId,
              isBusy:
                  state.isLoading &&
                  (state.activeOperation == LedgerOperation.load ||
                      state.activeOperation == LedgerOperation.selectLedger ||
                      state.activeOperation == LedgerOperation.refresh),
              isCreatingContact: state.isCreatingContact,
            ),
            builder: (context, view) {
              final ledger = _resolveLedger(view.ledgers, view.selectedLedger);
              final availableWallets = view.wallets;
              final ledgerCategories = ledger == null
                  ? const <Category>[]
                  : view.categories.where((category) => category.ledgerId == ledger.id).toList(growable: false);
              final sourceWallet = _resolveSourceWallet(
                availableWallets,
                fallbackWalletId: !_isEditing ? view.lastWalletId : null,
              );
              final destinationOptions = _destinationWalletOptions(availableWallets, sourceWallet?.id);
              final destinationWallet = _selectedType == TransactionType.transfer
                  ? _resolveDestinationWallet(destinationOptions)
                  : null;
              final categoryOptions = _categoryOptions(ledgerCategories);
              final fallbackCategoryId = !_isEditing && ledger != null
                  ? view.lastCategoryIds[LedgerState.lastCategoryKey(ledgerId: ledger.id, type: _selectedType)]
                  : null;
              final effectiveCategoryId = _resolveCategoryId(categoryOptions, fallbackCategoryId: fallbackCategoryId);
              String? effectiveCategoryName;
              for (final option in categoryOptions) {
                if (option.category.id == effectiveCategoryId) {
                  effectiveCategoryName = option.category.name;
                  break;
                }
              }

              final needsExchangeRate =
                  ledger != null &&
                  sourceWallet != null &&
                  sourceWallet.currencyCode.toUpperCase() != ledger.baseCurrencyCode.toUpperCase();
              final needsDestinationAmount =
                  _selectedType == TransactionType.transfer &&
                  sourceWallet != null &&
                  destinationWallet != null &&
                  sourceWallet.currencyCode.toUpperCase() != destinationWallet.currencyCode.toUpperCase();

              final isLendingMode =
                  !_isEditing &&
                  _selectedType == TransactionType.expense &&
                  _isLendingCategoryId(categoryId: effectiveCategoryId, categories: view.categories);
              final isSplitActive = _isSplit && _selectedType == TransactionType.expense && !isLendingMode;
              final draftPreview = TransactionFormDraft(
                ledgerId: ledger?.id ?? '',
                ledgerBaseCurrencyCode: ledger?.baseCurrencyCode ?? '',
                type: _selectedType,
                amountInput: _amountController.text,
                transactedAt: _transactedAt,
                incurredAt: _incurredAt,
                walletId: sourceWallet?.id,
                walletCurrencyCode: sourceWallet?.currencyCode,
                categoryId: effectiveCategoryId,
                isSplit: _isSplit,
                initiallyWasSplit: _initiallyWasSplit,
                splitRows: [
                  for (final row in _splitRows)
                    TransactionSplitRowDraft(contactId: row.contactId, amountInput: row.amountController.text),
                ],
                fallbackSplitTitle: effectiveCategoryName,
              );

              final canSubmit =
                  !view.isBusy &&
                  !_waitingForSplitHydration &&
                  !_isSplitSettledLocked &&
                  ledger != null &&
                  sourceWallet != null &&
                  (_selectedType == TransactionType.transfer ? destinationWallet != null : effectiveCategoryId != null);

              return AlertDialog(
                title: Text(_isEditing ? l10n.ledger_editTitle : l10n.ledger_createTitle),
                content: SizedBox(
                  width: AppContentWidth.narrow,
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
                                    ButtonSegment<TransactionType>(
                                      value: type,
                                      label: Text(l10n.transactionTypeLabel(type)),
                                    ),
                                ],
                                selected: <TransactionType>{_selectedType},
                                onSelectionChanged: (view.isBusy || _initiallyWasSplit || _waitingForSplitHydration)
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
                                          _splitError = null;
                                        });
                                      },
                              ),
                              AppGaps.contentBlock,
                              AppAmountField(
                                key: Key(AppKeys.ledger.formAmountField),
                                controller: _amountController,
                                currencyCode: sourceWallet?.currencyCode,
                                autofocus: true,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  setState(() {
                                    _amountError = null;
                                    if (isSplitActive) {
                                      _splitError = null;
                                    }
                                  });
                                },
                                labelText: isSplitActive
                                    ? l10n.ledger_form_split_totalAmountLabel
                                    : l10n.ledger_form_amountLabel,
                                hintText: l10n.ledger_form_amountHint,
                                suffixText: sourceWallet?.currencyCode,
                                errorText: _amountError,
                              ),
                              if (sourceWallet != null) ...[
                                Builder(
                                  builder: (context) {
                                    final suggestions = suggestAmountsMinor(
                                      rawInput: _amountController.text,
                                      currencyCode: sourceWallet.currencyCode,
                                    );
                                    if (suggestions.isEmpty) return const SizedBox.shrink();
                                    return Padding(
                                      padding: const EdgeInsets.only(top: AppGapSize.inlineItems),
                                      child: Wrap(
                                        spacing: AppGapSize.inlineItems,
                                        runSpacing: AppGapSize.inlineItems,
                                        children: [
                                          for (final minor in suggestions)
                                            ActionChip(
                                              key: Key(AppKeys.ledger.formAmountSuggestionChip(minor)),
                                              label: Text(formatMinorCurrency(minor, sourceWallet.currencyCode)),
                                              onPressed: view.isBusy
                                                  ? null
                                                  : () {
                                                      final rawFormatted = formatMinorAmountForInput(
                                                        minor,
                                                        sourceWallet.currencyCode,
                                                      );
                                                      final formatted = AmountInputFormatter(
                                                        currencyCode: sourceWallet.currencyCode,
                                                      ).formatText(rawFormatted);
                                                      _amountController.value = TextEditingValue(
                                                        text: formatted,
                                                        selection: TextSelection.collapsed(offset: formatted.length),
                                                      );
                                                      setState(() {
                                                        _amountError = null;
                                                        if (isSplitActive) {
                                                          _splitError = null;
                                                        }
                                                      });
                                                    },
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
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
                                  AppAmountField(
                                    key: Key(AppKeys.ledger.formDestinationAmountField),
                                    controller: _destinationAmountController,
                                    currencyCode: destinationWallet.currencyCode,
                                    textInputAction: TextInputAction.next,
                                    onChanged: (_) {
                                      if (_destinationAmountError != null) {
                                        setState(() => _destinationAmountError = null);
                                      }
                                    },
                                    labelText: l10n.ledger_form_destinationAmountLabel,
                                    hintText: l10n.ledger_form_amountHint,
                                    suffixText: destinationWallet.currencyCode,
                                    errorText: _destinationAmountError,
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
                                      key: ValueKey((
                                        ledger?.id,
                                        _selectedType,
                                        effectiveCategoryId,
                                        categoryOptions.length,
                                      )),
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
                                          DropdownMenuEntry<String>(
                                            value: option.category.id,
                                            label: option.displayName,
                                          ),
                                      ],
                                      onSelected: (value) {
                                        if (value == null) return;
                                        final selectedIsLending =
                                            !_isEditing &&
                                            _selectedType == TransactionType.expense &&
                                            _isLendingCategoryId(categoryId: value, categories: view.categories);
                                        setState(() {
                                          _selectedCategoryId = value;
                                          if (selectedIsLending) {
                                            _isSplit = false;
                                            _hasReminder = false;
                                            _splitError = null;
                                            _reminderTitleError = null;
                                            if (_selectedTagContactIds.length > 1) {
                                              final first = _selectedTagContactIds.first;
                                              _selectedTagContactIds
                                                ..clear()
                                                ..add(first);
                                            }
                                          }
                                        });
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
                                  if (_selectedType != TransactionType.transfer && !isLendingMode) ...[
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
                                      categoryName: effectiveCategoryName,
                                      isLendingMode: isLendingMode,
                                    );
                                  }
                                },
                                decoration: InputDecoration(
                                  labelText: l10n.ledger_form_noteLabel,
                                  hintText: l10n.ledger_form_noteHint,
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                              if (_selectedType == TransactionType.expense ||
                                  _selectedType == TransactionType.income) ...[
                                AppGaps.contentBlock,
                                _buildTagContactsCard(
                                  context: context,
                                  contacts: view.contacts,
                                  isBusy: view.isBusy,
                                  isCreatingContact: view.isCreatingContact,
                                  isSingleLendingBorrower: isLendingMode,
                                ),
                              ],
                              if (_selectedType == TransactionType.expense && !isLendingMode) ...[
                                AppGaps.contentBlock,
                                _buildReminderCard(context: context, dateFormat: dateFormat, isBusy: view.isBusy),
                                AppGaps.contentBlock,
                                _buildSplitBillCard(
                                  context: context,
                                  contacts: view.contacts,
                                  sourceWallet: sourceWallet,
                                  draft: draftPreview,
                                  isBusy: view.isBusy,
                                  isCreatingContact: view.isCreatingContact,
                                ),
                              ],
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
                    isLoading: view.isBusy || _waitingForSplitHydration,
                    onPressed: canSubmit
                        ? () => _submit(
                            ledger: ledger,
                            sourceWallet: sourceWallet,
                            destinationWallet: destinationWallet,
                            categoryId: effectiveCategoryId,
                            categoryName: effectiveCategoryName,
                            isLendingMode: isLendingMode,
                          )
                        : null,
                  ),
                ],
              );
            },
          ),
    );
  }

  /// Renders the optional event reminder toggle and configuration card for `expense` transactions.
  Widget _buildReminderCard({required BuildContext context, required DateFormat dateFormat, required bool isBusy}) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final presetMonths = const <int>[1, 3, 6, 12];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppCorner.compactControl,
        border: Border.all(color: colors.outlineVariant, width: _splitCardBorderWidth),
      ),
      child: Padding(
        padding: AppInsets.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(LucideIcons.bellRing, size: AppSize.smallIconSize, color: colors.primary),
                AppGaps.inlineItems,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.ledger_form_reminder_label,
                        style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                      ),
                      Text(
                        l10n.ledger_form_reminder_hint,
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                AppGaps.inlineItems,
                Switch(
                  key: Key(AppKeys.ledger.formReminderToggle),
                  value: _hasReminder,
                  onChanged: isBusy
                      ? null
                      : (enabled) {
                          setState(() {
                            _hasReminder = enabled;
                            _reminderTitleError = null;
                          });
                        },
                ),
              ],
            ),
            if (_hasReminder) ...[
              AppGaps.items,
              _DateFieldButton(
                key: Key(AppKeys.ledger.formReminderDateField),
                label: l10n.ledger_form_reminder_dateLabel,
                formattedDate: dateFormat.format(_reminderAt),
                onPressed: isBusy ? null : _pickReminderDate,
              ),
              AppGaps.items,
              Wrap(
                spacing: AppGapSize.inlineItems,
                runSpacing: AppGapSize.inlineItems,
                children: [
                  for (final months in presetMonths)
                    ActionChip(
                      key: Key(AppKeys.ledger.formReminderPresetChip(months)),
                      label: Text(
                        months == 12
                            ? l10n.ledger_form_reminder_presetOneYear
                            : l10n.ledger_form_reminder_presetMonths(months),
                      ),
                      onPressed: isBusy
                          ? null
                          : () {
                              setState(() {
                                _reminderAt = TransactionFormDraft.addCalendarMonths(_transactedAt, months);
                              });
                            },
                    ),
                ],
              ),
              AppGaps.items,
              TextField(
                key: Key(AppKeys.ledger.formReminderTitleField),
                controller: _reminderTitleController,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_reminderTitleError != null) {
                    setState(() => _reminderTitleError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.ledger_form_reminder_titleLabel,
                  hintText: l10n.ledger_form_reminder_titleHint,
                  helperText: l10n.ledger_form_reminder_titleHelper,
                  errorText: _reminderTitleError,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Returns `true` when [categoryId] resolves to the `"Cho vay"` category (or one of its subcategories).
  bool _isLendingCategoryId({required String? categoryId, required List<Category> categories}) {
    if (categoryId == null) return false;
    Category? selected;
    for (final category in categories) {
      if (category.id == categoryId) {
        selected = category;
        break;
      }
    }
    if (selected == null || selected.type != CategoryType.expense) return false;
    String? parentName;
    if (selected.parentId != null) {
      for (final category in categories) {
        if (category.id == selected.parentId) {
          parentName = category.name;
          break;
        }
      }
    }
    return TransactionFormDraft.isLendingCategoryName(categoryName: selected.name, parentCategoryName: parentName);
  }

  /// Renders the optional contact-tagging card (or single-borrower picker when creating a `"Cho vay"` loan).
  Widget _buildTagContactsCard({
    required BuildContext context,
    required List<Contact> contacts,
    required bool isBusy,
    required bool isCreatingContact,
    required bool isSingleLendingBorrower,
  }) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final effectiveSelectedIds = isSingleLendingBorrower
        ? _selectedTagContactIds.take(1).toSet()
        : _selectedTagContactIds;
    final availableContacts = contacts
        .where((contact) => !effectiveSelectedIds.contains(contact.id))
        .toList(growable: false);
    final selectedContacts = contacts
        .where((contact) => effectiveSelectedIds.contains(contact.id))
        .toList(growable: false);
    final showDropdown = availableContacts.isNotEmpty && (!isSingleLendingBorrower || selectedContacts.isEmpty);

    return DecoratedBox(
      key: Key(AppKeys.ledger.formTagContactsSection),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppCorner.compactControl,
        border: Border.all(color: colors.outlineVariant, width: _splitCardBorderWidth),
      ),
      child: Padding(
        padding: AppInsets.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(LucideIcons.userPlus, size: AppSize.smallIconSize, color: colors.primary),
                AppGaps.inlineItems,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isSingleLendingBorrower ? l10n.ledger_form_lending_label : l10n.ledger_form_tags_label,
                        style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                      ),
                      Text(
                        isSingleLendingBorrower ? l10n.ledger_form_lending_hint : l10n.ledger_form_tags_hint,
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                AppGaps.inlineItems,
                AppButton(
                  key: Key(AppKeys.ledger.formTagQuickAddContactButton),
                  variant: AppButtonVariant.tertiary,
                  size: AppButtonSize.small,
                  icon: Icon(_isAddingTagContact ? LucideIcons.x : LucideIcons.plus, size: AppSize.smallIconSize),
                  label: _isAddingTagContact ? l10n.common_cancel : l10n.ledger_form_split_newContact,
                  onPressed: (isBusy || isCreatingContact)
                      ? null
                      : () => setState(() => _isAddingTagContact = !_isAddingTagContact),
                ),
              ],
            ),
            if (_isAddingTagContact) ...[
              AppGaps.items,
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      key: Key(AppKeys.ledger.formTagQuickAddContactNameField),
                      controller: _newTagContactController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _saveQuickAddContact(contacts, target: _ContactCreateTarget.tag),
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: l10n.ledger_form_split_contactNameLabel,
                        hintText: l10n.ledger_form_split_contactNameHint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  AppGaps.inlineItems,
                  AppButton(
                    key: Key(AppKeys.ledger.formTagQuickAddContactSaveButton),
                    variant: AppButtonVariant.primary,
                    size: AppButtonSize.small,
                    label: l10n.ledger_form_split_saveContact,
                    isLoading: isCreatingContact,
                    onPressed: isCreatingContact
                        ? null
                        : () => _saveQuickAddContact(contacts, target: _ContactCreateTarget.tag),
                  ),
                ],
              ),
            ],
            AppGaps.items,
            if (contacts.isEmpty)
              Text(
                l10n.ledger_form_tags_noContacts,
                style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              )
            else ...[
              if (showDropdown)
                KeyedSubtree(
                  key: Key(AppKeys.ledger.formTagContactDropdown),
                  child: DropdownMenu<String>(
                    key: ValueKey((availableContacts.length, effectiveSelectedIds.length, isSingleLendingBorrower)),
                    expandedInsets: EdgeInsets.zero,
                    menuHeight: AppSize.dropdownMenuMaxHeight,
                    requestFocusOnTap: false,
                    enableFilter: false,
                    enableSearch: false,
                    enabled: !isBusy,
                    label: Text(l10n.ledger_form_split_contactLabel),
                    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                    dropdownMenuEntries: [
                      for (final contact in availableContacts)
                        DropdownMenuEntry<String>(value: contact.id, label: contact.name),
                    ],
                    onSelected: (value) {
                      if (value == null) return;
                      setState(() {
                        if (isSingleLendingBorrower) {
                          _selectedTagContactIds
                            ..clear()
                            ..add(value);
                        } else {
                          _selectedTagContactIds.add(value);
                        }
                      });
                    },
                  ),
                ),
              if (selectedContacts.isNotEmpty) ...[
                if (showDropdown) AppGaps.items,
                Wrap(
                  spacing: AppGapSize.inlineItems,
                  runSpacing: AppGapSize.textPair,
                  children: [
                    for (final contact in selectedContacts)
                      InputChip(
                        key: Key(AppKeys.ledger.formTagContactChip(contact.id)),
                        avatar: const Icon(LucideIcons.user, size: AppSize.colorDotSize),
                        label: Text(contact.name),
                        onDeleted: isBusy ? null : () => setState(() => _selectedTagContactIds.remove(contact.id)),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// Renders the inline bill-splitting toggle, participant rows, quick-add contact form, and live summary.
  Widget _buildSplitBillCard({
    required BuildContext context,
    required List<Contact> contacts,
    required Wallet? sourceWallet,
    required TransactionFormDraft draft,
    required bool isBusy,
    required bool isCreatingContact,
  }) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final currency = sourceWallet?.currencyCode ?? '';
    final isSplitActive = _isSplit && _selectedType == TransactionType.expense;
    final myShareMinor = draft.parsedMyShareMinor;
    final othersTotalMinor = draft.parsedOthersTotalMinor;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppCorner.compactControl,
        border: Border.all(color: colors.outlineVariant, width: _splitCardBorderWidth),
      ),
      child: Padding(
        padding: AppInsets.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(LucideIcons.users, size: AppSize.smallIconSize, color: colors.primary),
                AppGaps.inlineItems,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.ledger_form_split_toggleLabel,
                        style: context.textTheme.titleSmall?.semiBold.copyWith(color: colors.onSurface),
                      ),
                      Text(
                        l10n.ledger_form_split_toggleHint,
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                AppGaps.inlineItems,
                Switch(
                  key: Key(AppKeys.ledger.formSplitToggle),
                  value: _isSplit,
                  onChanged: (isBusy || _waitingForSplitHydration || _isSplitSettledLocked)
                      ? null
                      : (enabled) {
                          setState(() {
                            _isSplit = enabled;
                            _splitError = null;
                            if (enabled && _splitRows.isEmpty) {
                              _splitRows.add(_SplitParticipantRowState(contactId: _firstUnselectedContactId(contacts)));
                            }
                          });
                        },
                ),
              ],
            ),
            if (_waitingForSplitHydration) ...[
              AppGaps.items,
              Row(
                children: [
                  const SizedBox.square(
                    dimension: AppSize.smallIconSize,
                    child: CircularProgressIndicator(strokeWidth: _splitLoadingStrokeWidth),
                  ),
                  AppGaps.inlineItems,
                  Expanded(
                    child: Text(
                      l10n.ledger_form_split_loading,
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ] else if (_isSplitSettledLocked) ...[
              AppGaps.items,
              DecoratedBox(
                key: Key(AppKeys.ledger.formSplitSettledBanner),
                decoration: BoxDecoration(color: colors.errorContainer, borderRadius: AppCorner.compactControl),
                child: Padding(
                  padding: AppInsets.segmentedTab,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.lock, size: AppSize.smallIconSize, color: colors.onErrorContainer),
                      AppGaps.inlineItems,
                      Expanded(
                        child: Text(
                          l10n.ledger_form_split_settledWarning,
                          style: context.textTheme.bodySmall?.copyWith(color: colors.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (isSplitActive && !_waitingForSplitHydration) ...[
              AppGaps.contentBlock,
              Wrap(
                spacing: AppGapSize.inlineItems,
                runSpacing: AppGapSize.inlineItems,
                children: [
                  AppButton(
                    key: Key(AppKeys.ledger.formSplitEvenButton),
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.small,
                    icon: const Icon(LucideIcons.equal, size: AppSize.smallIconSize),
                    label: l10n.ledger_form_split_splitEvenly,
                    onPressed: (isBusy || _isSplitSettledLocked) ? null : () => _applyEqualSplit(sourceWallet),
                  ),
                  AppButton(
                    key: Key(AppKeys.ledger.formAddSplitParticipantButton),
                    variant: AppButtonVariant.tertiary,
                    size: AppButtonSize.small,
                    icon: const Icon(LucideIcons.userPlus, size: AppSize.smallIconSize),
                    label: l10n.ledger_form_split_addPerson,
                    onPressed: (isBusy || _isSplitSettledLocked) ? null : () => _addSplitRow(contacts),
                  ),
                  AppButton(
                    key: Key(AppKeys.ledger.formQuickAddContactButton),
                    variant: AppButtonVariant.tertiary,
                    size: AppButtonSize.small,
                    icon: Icon(_isAddingContact ? LucideIcons.x : LucideIcons.plus, size: AppSize.smallIconSize),
                    label: _isAddingContact ? l10n.common_cancel : l10n.ledger_form_split_newContact,
                    onPressed: (isBusy || _isSplitSettledLocked || isCreatingContact)
                        ? null
                        : () => setState(() => _isAddingContact = !_isAddingContact),
                  ),
                ],
              ),
              if (_isAddingContact) ...[
                AppGaps.items,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: TextField(
                        key: Key(AppKeys.ledger.formQuickAddContactNameField),
                        controller: _newContactController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _saveQuickAddContact(contacts),
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: l10n.ledger_form_split_contactNameLabel,
                          hintText: l10n.ledger_form_split_contactNameHint,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    AppGaps.inlineItems,
                    AppButton(
                      key: Key(AppKeys.ledger.formQuickAddContactSaveButton),
                      variant: AppButtonVariant.primary,
                      size: AppButtonSize.small,
                      label: l10n.ledger_form_split_saveContact,
                      isLoading: isCreatingContact,
                      onPressed: isCreatingContact ? null : () => _saveQuickAddContact(contacts),
                    ),
                  ],
                ),
              ],
              if (contacts.isEmpty && _splitRows.every((row) => row.fallbackContactName == null)) ...[
                AppGaps.items,
                Text(
                  l10n.ledger_form_split_noContacts,
                  style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
              for (var i = 0; i < _splitRows.length; i++) ...[
                AppGaps.items,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: KeyedSubtree(
                        key: Key(AppKeys.ledger.formSplitParticipantContactField(i)),
                        child: DropdownMenu<String>(
                          key: ValueKey((i, _splitRows[i].contactId, contacts.length)),
                          initialSelection: _splitRows[i].contactId,
                          expandedInsets: EdgeInsets.zero,
                          menuHeight: AppSize.dropdownMenuMaxHeight,
                          requestFocusOnTap: false,
                          enableFilter: false,
                          enableSearch: false,
                          enabled: !isBusy && !_isSplitSettledLocked,
                          label: Text(l10n.ledger_form_split_contactLabel),
                          inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                          dropdownMenuEntries: _contactEntriesForRow(i, contacts),
                          onSelected: (value) {
                            if (value == null) return;
                            setState(() {
                              _splitRows[i].contactId = value;
                              _splitRows[i].fallbackContactName = null;
                              _splitError = null;
                            });
                          },
                        ),
                      ),
                    ),
                    AppGaps.inlineItems,
                    SizedBox(
                      width: _splitAmountFieldWidth,
                      child: AppAmountField(
                        key: Key(AppKeys.ledger.formSplitParticipantAmountField(i)),
                        controller: _splitRows[i].amountController,
                        currencyCode: currency.isEmpty ? null : currency,
                        enabled: !isBusy && !_isSplitSettledLocked,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() => _splitError = null),
                        labelText: l10n.ledger_form_split_shareLabel,
                        hintText: l10n.ledger_form_amountHint,
                        suffixText: currency.isEmpty ? null : currency,
                      ),
                    ),
                    IconButton(
                      key: Key(AppKeys.ledger.formSplitParticipantRemoveButton(i)),
                      tooltip: l10n.ledger_form_split_removePerson,
                      onPressed: (isBusy || _isSplitSettledLocked) ? null : () => _removeSplitRow(i),
                      icon: const Icon(LucideIcons.x, size: AppSize.smallIconSize),
                    ),
                  ],
                ),
              ],
              if (_splitRows.isNotEmpty && currency.isNotEmpty) ...[
                AppGaps.contentBlock,
                Divider(height: _splitCardBorderWidth, thickness: _splitCardBorderWidth, color: colors.outlineVariant),
                AppGaps.items,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.ledger_form_split_myShareLabel,
                        style: context.textTheme.bodySmall?.semiBold.copyWith(color: colors.onSurface),
                      ),
                    ),
                    Text(
                      myShareMinor != null ? formatMinorCurrency(myShareMinor, currency) : '—',
                      style: context.textTheme.bodyMedium?.semiBold.copyWith(
                        fontFamily: AppFontFamily.mono,
                        color: myShareMinor != null && myShareMinor <= 0 ? colors.error : colors.onSurface,
                      ),
                    ),
                  ],
                ),
                AppGaps.textPair,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.ledger_form_split_othersTotalLabel(_splitRows.length),
                        style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                    Text(
                      othersTotalMinor != null ? formatMinorCurrency(othersTotalMinor, currency) : '—',
                      style: context.textTheme.bodySmall?.copyWith(
                        fontFamily: AppFontFamily.mono,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
              if (_splitError != null) ...[
                AppGaps.items,
                Text(_splitError!, style: context.textTheme.bodySmall?.copyWith(color: colors.error)),
              ],
            ],
          ],
        ),
      ),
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
