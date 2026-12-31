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
import '../../ledger/bloc/ledger_bloc.dart';
import '../../ledger/models/models.dart';
import '../bloc/loans_bloc.dart';
import '../models/models.dart';

/// Maximum number of lines shown in the optional settlement note input field.
const _noteMaxLines = 2;

/// Opens a modal dialog for recording a principal repayment/collection (and optional interest) against [debt].
Future<DebtSettlementFormResult?> showDebtSettlementDialog(BuildContext context, {required Debt debt}) {
  final bloc = context.read<LoansBloc>();
  List<Transaction> existingTransactions;
  try {
    existingTransactions = context.read<LedgerBloc>().state.transactions;
  } on ProviderNotFoundException {
    existingTransactions = const <Transaction>[];
  }
  return showDialog<DebtSettlementFormResult>(
    context: context,
    builder: (_) => BlocProvider<LoansBloc>.value(
      value: bloc,
      child: _DebtSettlementDialog(debt: debt, existingTransactions: existingTransactions),
    ),
  );
}

/// Stateful modal form for recording a settlement on a [Debt].
class _DebtSettlementDialog extends StatefulWidget {
  /// Creates the settlement dialog.
  const _DebtSettlementDialog({required this.debt, this.existingTransactions = const <Transaction>[]});

  /// Debt being repaid or collected.
  final Debt debt;

  /// Existing ledger transactions used to order newly created settlement transactions after earlier entries on the same day.
  final List<Transaction> existingTransactions;

  @override
  State<_DebtSettlementDialog> createState() => _DebtSettlementDialogState();
}

/// State managing controllers, wallet currency filtering, interest category linkage, and validation.
class _DebtSettlementDialogState extends State<_DebtSettlementDialog> {
  /// Principal amount text controller prefilled with the remaining balance.
  late final TextEditingController _principalController;

  /// Optional interest amount text controller.
  final _interestController = TextEditingController();

  /// Optional note text controller.
  final _noteController = TextEditingController();

  /// Whether recording this settlement should create wallet cash-flow transactions.
  bool _recordTransaction = true;

  /// Selected ledger identifier.
  String? _selectedLedgerId;

  /// Selected wallet identifier matching `debt.currencyCode`.
  String? _selectedWalletId;

  /// Selected category identifier for optional interest.
  String? _selectedInterestCategoryId;

  /// Settlement date resolved identically to regular transaction creation.
  DateTime _settledAt = DateTime.now();

  /// Resolves [pickedDate] using [LedgerDayGroup.resolveTimestampForDate] so the settlement transaction
  /// sorts after existing transactions on the same day, matching regular transaction creation.
  DateTime _resolveSettledTimestamp(DateTime pickedDate) => LedgerDayGroup.resolveTimestampForDate(
    pickedDate: pickedDate,
    existingTransactions: widget.existingTransactions,
    dateBasis: TransactionDateBasis.transactedAt,
  );

  /// Inline validation errors.
  String? _principalError;
  String? _interestError;

  /// Matching wallets sharing the debt's currency code.
  List<Wallet> _matchingWallets(List<Wallet> wallets) {
    final code = widget.debt.currencyCode.toUpperCase();
    return wallets.where((wallet) => wallet.currencyCode.toUpperCase() == code).toList(growable: false);
  }

  /// Eligible interest categories matching the debt direction (`income` for receivable, `expense` for payable).
  List<Category> _interestCategories(List<Category> categories, String? ledgerId) {
    if (ledgerId == null) return const <Category>[];
    final targetType = widget.debt.direction == DebtDirection.receivable ? CategoryType.income : CategoryType.expense;
    return categories
        .where((category) => category.ledgerId == ledgerId && category.type == targetType)
        .toList(growable: false);
  }

  /// Preferred default category name for debt interest matching [Debt.direction].
  String get _defaultInterestCategoryName => widget.debt.direction == DebtDirection.receivable ? 'thu nợ' : 'trả nợ';

  /// Resolves the default interest category (preferring `"Thu nợ"` / `"Trả nợ"`, then `"Khác"`).
  String? _resolveInterestCategoryId(List<Category> options) {
    if (options.isEmpty) return null;
    for (final category in options) {
      if (category.id == _selectedInterestCategoryId) return category.id;
    }
    final preferredName = _defaultInterestCategoryName;
    for (final category in options) {
      if (category.parentId == null && category.name.trim().toLowerCase() == preferredName) {
        return category.id;
      }
    }
    for (final category in options) {
      if (category.name.trim().toLowerCase() == preferredName) return category.id;
    }
    for (final category in options) {
      if (category.isSystem) return category.id;
    }
    return options.first.id;
  }

  @override
  void initState() {
    super.initState();
    final state = context.read<LoansBloc>().state;
    final debt = widget.debt;
    _principalController = TextEditingController(
      text: formatMinorAmountForInput(debt.remainingMinor, debt.currencyCode),
    );
    _selectedLedgerId = _resolveInitialLedgerId(state.ledgers, debt.originLedgerId);
    final wallets = _matchingWallets(state.wallets);
    _selectedWalletId = _resolveInitialWalletId(wallets, debt.originWalletId);
    _recordTransaction = debt.originTransactionId != null;
    final categories = _interestCategories(state.categories, _selectedLedgerId);
    _selectedInterestCategoryId = _resolveInterestCategoryId(categories);
  }

  /// Resolves the initial ledger, preferring [originLedgerId] when available in [ledgers].
  String? _resolveInitialLedgerId(List<Ledger> ledgers, String? originLedgerId) {
    if (ledgers.isEmpty) return null;
    if (originLedgerId != null) {
      for (final ledger in ledgers) {
        if (ledger.id == originLedgerId) return ledger.id;
      }
    }
    return ledgers.first.id;
  }

  /// Resolves the initial wallet, preferring [originWalletId] when available in [wallets].
  String? _resolveInitialWalletId(List<Wallet> wallets, String? originWalletId) {
    if (wallets.isEmpty) return null;
    if (originWalletId != null) {
      for (final wallet in wallets) {
        if (wallet.id == originWalletId) return wallet.id;
      }
    }
    return wallets.first.id;
  }

  @override
  void dispose() {
    _principalController.dispose();
    _interestController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Validates the settlement form and pops a [DebtSettlementFormResult] when valid.
  void _submit(LoansState state) {
    final l10n = context.l10n;
    final currency = widget.debt.currencyCode;
    final principalMinor = parseAmountToMinor(_principalController.text, currency);
    final rawInterest = _interestController.text.trim();
    final interestMinor = rawInterest.isEmpty ? 0 : parseSignedAmountToMinor(rawInterest, currency);

    String? principalErr;
    String? interestErr;

    if (principalMinor == null || principalMinor <= 0) {
      principalErr = l10n.loans_form_amountInvalid;
    } else if (principalMinor > widget.debt.remainingMinor) {
      principalErr = l10n.loans_settlement_principalExceeds(formatMinorCurrency(widget.debt.remainingMinor, currency));
    }

    if (interestMinor == null || interestMinor < 0) {
      interestErr = l10n.loans_settlement_interestInvalid;
    }

    if (principalErr != null || interestErr != null) {
      setState(() {
        _principalError = principalErr;
        _interestError = interestErr;
      });
      return;
    }

    final matchingWallets = _matchingWallets(state.wallets);
    final effectiveLedgerId = _selectedLedgerId ?? (state.ledgers.isNotEmpty ? state.ledgers.first.id : null);
    final effectiveWalletId = _selectedWalletId ?? (matchingWallets.isNotEmpty ? matchingWallets.first.id : null);
    final interestCategoryOptions = _interestCategories(state.categories, effectiveLedgerId);
    final effectiveInterestCategoryId = _resolveInterestCategoryId(interestCategoryOptions);

    Navigator.of(context).pop(
      DebtSettlementFormResult(
        principalMinor: principalMinor!,
        interestMinor: interestMinor!,
        settledAt: _resolveSettledTimestamp(_settledAt),
        recordTransaction: _recordTransaction && effectiveLedgerId != null && effectiveWalletId != null,
        ledgerId: _recordTransaction ? effectiveLedgerId : null,
        walletId: _recordTransaction ? effectiveWalletId : null,
        interestCategoryId: (_recordTransaction && interestMinor > 0) ? effectiveInterestCategoryId : null,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final dateFormat = DateFormat(l10n.settings_shortDate);
    final isReceivable = widget.debt.direction == DebtDirection.receivable;
    final currency = widget.debt.currencyCode;

    return BlocBuilder<LoansBloc, LoansState>(
      builder: (context, state) {
        final matchingWallets = _matchingWallets(state.wallets);
        final canRecordWallet = state.ledgers.isNotEmpty && matchingWallets.isNotEmpty;
        final interestOptions = _interestCategories(state.categories, _selectedLedgerId);
        final effectiveInterestCategoryId = _resolveInterestCategoryId(interestOptions);
        final parsedInterest = _interestController.text.trim().isEmpty
            ? 0
            : (parseSignedAmountToMinor(_interestController.text, currency) ?? 0);
        final showInterestCategory = _recordTransaction && canRecordWallet && parsedInterest > 0;

        return AlertDialog(
          title: Text(isReceivable ? l10n.loans_settlement_collectTitle : l10n.loans_settlement_repayTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppContentWidth.narrow),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.debt.title, style: context.textTheme.titleSmall?.semiBold),
                  AppGaps.textPair,
                  Text(
                    '${l10n.loans_remaining_label}: ${formatMinorCurrency(widget.debt.remainingMinor, currency)}',
                    style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  AppGaps.contentBlock,
                  AppAmountField(
                    key: Key(AppKeys.loans.settlementPrincipalField),
                    controller: _principalController,
                    currencyCode: currency,
                    autofocus: true,
                    onChanged: (_) {
                      if (_principalError != null) setState(() => _principalError = null);
                    },
                    labelText: l10n.loans_settlement_principalLabel,
                    suffixText: currency,
                    errorText: _principalError,
                  ),
                  AppGaps.contentBlock,
                  AppAmountField(
                    key: Key(AppKeys.loans.settlementInterestField),
                    controller: _interestController,
                    currencyCode: currency,
                    onChanged: (_) => setState(() => _interestError = null),
                    labelText: l10n.loans_settlement_interestLabel,
                    suffixText: currency,
                    errorText: _interestError,
                  ),
                  AppGaps.contentBlock,
                  SwitchListTile(
                    key: Key(AppKeys.loans.settlementRecordWalletSwitch),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.loans_settlement_recordWalletLabel, style: context.textTheme.bodyMedium?.semiBold),
                    subtitle: Text(
                      canRecordWallet
                          ? l10n.loans_settlement_recordWalletSubtitle
                          : l10n.loans_settlement_noMatchingWallet(currency),
                      style: context.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    value: _recordTransaction && canRecordWallet,
                    onChanged: canRecordWallet ? (value) => setState(() => _recordTransaction = value) : null,
                  ),
                  if (_recordTransaction && canRecordWallet) ...[
                    AppGaps.formField,
                    DropdownMenu<String>(
                      key: Key(AppKeys.loans.settlementLedgerField),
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
                        if (value == null) return;
                        setState(() {
                          _selectedLedgerId = value;
                          _selectedInterestCategoryId = null;
                        });
                      },
                    ),
                    AppGaps.formField,
                    DropdownMenu<String>(
                      key: Key(AppKeys.loans.settlementWalletField),
                      initialSelection: _selectedWalletId,
                      expandedInsets: EdgeInsets.zero,
                      menuHeight: AppSize.dropdownMenuMaxHeight,
                      requestFocusOnTap: false,
                      enableFilter: false,
                      enableSearch: false,
                      label: Text(l10n.loans_form_walletLabel),
                      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                      dropdownMenuEntries: [
                        for (final wallet in matchingWallets)
                          DropdownMenuEntry<String>(value: wallet.id, label: '${wallet.name} (${wallet.currencyCode})'),
                      ],
                      onSelected: (value) {
                        if (value != null) setState(() => _selectedWalletId = value);
                      },
                    ),
                    if (showInterestCategory && interestOptions.isNotEmpty) ...[
                      AppGaps.formField,
                      KeyedSubtree(
                        key: Key(AppKeys.loans.settlementInterestCategoryField),
                        child: DropdownMenu<String>(
                          key: ValueKey((_selectedLedgerId, effectiveInterestCategoryId, interestOptions.length)),
                          initialSelection: effectiveInterestCategoryId,
                          expandedInsets: EdgeInsets.zero,
                          menuHeight: AppSize.dropdownMenuMaxHeight,
                          requestFocusOnTap: false,
                          enableFilter: false,
                          enableSearch: false,
                          label: Text(l10n.loans_settlement_interestCategoryLabel),
                          inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                          dropdownMenuEntries: [
                            for (final category in interestOptions)
                              DropdownMenuEntry<String>(value: category.id, label: category.name),
                          ],
                          onSelected: (value) {
                            if (value != null) setState(() => _selectedInterestCategoryId = value);
                          },
                        ),
                      ),
                    ],
                  ],
                  AppGaps.contentBlock,
                  OutlinedButton.icon(
                    key: Key(AppKeys.loans.settlementDateField),
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _settledAt,
                        firstDate: DateTime(now.year - 20),
                        lastDate: DateTime(now.year + 20),
                      );
                      if (picked != null && mounted) {
                        setState(() => _settledAt = _resolveSettledTimestamp(picked));
                      }
                    },
                    icon: const Icon(LucideIcons.calendar, size: AppSize.smallIconSize),
                    label: Text('${l10n.loans_settlement_dateLabel}: ${dateFormat.format(_settledAt)}'),
                  ),
                  AppGaps.contentBlock,
                  TextField(
                    key: Key(AppKeys.loans.settlementNoteField),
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
              key: Key(AppKeys.loans.settlementCancelButton),
              variant: AppButtonVariant.tertiary,
              label: l10n.common_cancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
            AppButton(
              key: Key(AppKeys.loans.settlementSubmitButton),
              variant: AppButtonVariant.primary,
              label: isReceivable ? l10n.loans_settlement_submitCollect : l10n.loans_settlement_submitRepay,
              onPressed: () => _submit(state),
            ),
          ],
        );
      },
    );
  }
}
