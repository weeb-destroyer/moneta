import 'package:domain_shared/domain_shared.dart';
import 'package:shared/shared.dart';

import '../../../models/models.dart';

/// Editable draft representing a single counterparty share row inside a split-bill expense form.
class TransactionSplitRowDraft {
  /// Creates a split-bill participant row draft.
  const TransactionSplitRowDraft({this.contactId, this.amountInput = ''});

  /// Selected counterparty contact identifier, or `null` when unselected.
  final String? contactId;

  /// Raw share amount text entered by the user.
  final String amountInput;
}

/// Validated share payload for a single counterparty included in a split-bill submission.
class TransactionSplitShareResult {
  /// Creates a validated split share result.
  const TransactionSplitShareResult({
    required this.contactId,
    required this.amountMinor,
    required this.baseAmountMinor,
  });

  /// Counterparty contact identifier.
  final String contactId;

  /// Positive share amount in minor units of the source wallet currency.
  final int amountMinor;

  /// Positive share amount converted to minor units of the ledger base currency.
  final int baseAmountMinor;
}

/// Editable draft representing transaction form inputs and their presentation validation rules.
class TransactionFormDraft {
  /// Creates a transaction form draft.
  const TransactionFormDraft({
    required this.ledgerId,
    required this.ledgerBaseCurrencyCode,
    required this.type,
    required this.amountInput,
    required this.transactedAt,
    required this.incurredAt,
    this.walletId,
    this.walletCurrencyCode,
    this.categoryId,
    this.destinationWalletId,
    this.destinationWalletCurrencyCode,
    this.destinationAmountInput = '',
    this.exchangeRateInput = '1',
    this.description = '',
    this.note = '',
    this.isSplit = false,
    this.initiallyWasSplit = false,
    this.splitRows = const <TransactionSplitRowDraft>[],
    this.fallbackSplitTitle,
    this.contactIds = const <String>[],
    this.hasReminder = false,
    this.reminderAt,
    this.reminderTitle = '',
    this.createLendingDebt = false,
  });

  /// Normalized category name that triggers automatic receivable loan creation.
  static const String lendingCategoryKey = 'cho vay';

  /// Returns `true` when [categoryName] or its parent [parentCategoryName] represents the `"Cho vay"` category.
  static bool isLendingCategoryName({required String? categoryName, String? parentCategoryName}) {
    if (categoryName?.normalizeForSearch() == lendingCategoryKey) return true;
    return parentCategoryName?.normalizeForSearch() == lendingCategoryKey;
  }

  /// Maximum allowed character count for [description] after trimming.
  static const int maxDescriptionLength = 200;

  /// Maximum allowed character count for [reminderTitle] after trimming.
  static const int maxReminderTitleLength = 200;

  /// Maximum allowed character count for a split bill's debt title.
  static const int maxSplitTitleLength = 150;

  /// Owning ledger identifier.
  final String ledgerId;

  /// Base currency code of the owning ledger.
  final String ledgerBaseCurrencyCode;

  /// Selected transaction direction.
  final TransactionType type;

  /// Raw amount string entered by the user for the source wallet (or total bill when [isSplit] is enabled).
  final String amountInput;

  /// Cash-basis transaction date chosen by the user.
  final DateTime transactedAt;

  /// Accrual-basis incurred date chosen by the user (ignored for transfers).
  final DateTime incurredAt;

  /// Selected source wallet identifier.
  final String? walletId;

  /// Currency code of the selected source wallet.
  final String? walletCurrencyCode;

  /// Selected category identifier for `expense` and `income` transactions.
  final String? categoryId;

  /// Selected destination wallet identifier for `transfer` transactions.
  final String? destinationWalletId;

  /// Currency code of the selected destination wallet for `transfer` transactions.
  final String? destinationWalletCurrencyCode;

  /// Raw received amount string entered for cross-currency transfers.
  final String destinationAmountInput;

  /// Raw exchange rate string entered when source wallet currency differs from ledger base currency.
  final String exchangeRateInput;

  /// Raw human-readable transaction description entered by the user.
  final String description;

  /// Raw free-form user note.
  final String note;

  /// Whether bill splitting is enabled for this expense transaction.
  final bool isSplit;

  /// Whether the edited transaction originally had split-bill participants in storage.
  final bool initiallyWasSplit;

  /// Counterparty share rows entered when [isSplit] is enabled.
  final List<TransactionSplitRowDraft> splitRows;

  /// Fallback title (such as the selected category name) used for linked debts when [description] is empty.
  final String? fallbackSplitTitle;

  /// Optional contact IDs tagged on this `expense` or `income` transaction.
  final List<String> contactIds;

  /// Whether an event reminder is enabled for this `expense` transaction.
  final bool hasReminder;

  /// Scheduled event reminder date when [hasReminder] is enabled.
  final DateTime? reminderAt;

  /// Optional custom reminder title entered by the user (falls back to [description] or [fallbackSplitTitle]).
  final String reminderTitle;

  /// Whether saving this expense should automatically create a receivable loan (`create_debt` RPC).
  final bool createLendingDebt;

  /// Adds [months] calendar months to [base], clamping the day of month to the target month's last day.
  static DateTime addCalendarMonths(DateTime base, int months) {
    final totalMonths = (base.year * 12 + (base.month - 1)) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = base.day <= lastDayOfTargetMonth ? base.day : lastDayOfTargetMonth;
    return DateTime(targetYear, targetMonth, clampedDay, base.hour, base.minute, base.second);
  }

  /// Computes the equal per-person minor-unit share for [participantCount] others plus the user.
  ///
  /// Returns `null` when [participantCount] is not positive or [totalMinor] is too small for everyone
  /// (including the user) to receive at least `1` minor unit. Any integer division remainder is absorbed
  /// by the user's own share (`totalMinor - share * participantCount`).
  static int? computeEqualSplitMinor({required int totalMinor, required int participantCount}) {
    if (participantCount <= 0) return null;
    final peopleCount = participantCount + 1;
    if (totalMinor < peopleCount) return null;
    return totalMinor ~/ peopleCount;
  }

  /// Parsed positive minor-unit amount for the source wallet (total bill when splitting), or `null` when invalid.
  int? get parsedAmountMinor {
    final currency = walletCurrencyCode;
    if (currency == null || currency.isEmpty) return null;
    return parseAmountToMinor(amountInput, currency);
  }

  /// Whether the source wallet currency differs from the ledger base currency.
  bool get requiresExchangeRate {
    final source = walletCurrencyCode?.toUpperCase();
    if (source == null || source.isEmpty) return false;
    return source != ledgerBaseCurrencyCode.toUpperCase();
  }

  /// Effective positive exchange rate to the ledger base currency, or `null` when invalid.
  double? get parsedExchangeRate {
    if (!requiresExchangeRate) return 1.0;
    return parsePositiveExchangeRate(exchangeRateInput);
  }

  /// Whether a transfer involves two different currencies and requires an explicit destination amount.
  bool get requiresDestinationAmount {
    if (type != TransactionType.transfer) return false;
    final source = walletCurrencyCode?.toUpperCase();
    final destination = destinationWalletCurrencyCode?.toUpperCase();
    if (source == null || destination == null) return false;
    return source != destination;
  }

  /// Effective positive received minor-unit amount for transfers, or `null` when invalid or not a transfer.
  int? get parsedDestinationAmountMinor {
    if (type != TransactionType.transfer) return null;
    if (!requiresDestinationAmount) return parsedAmountMinor;
    final destinationCurrency = destinationWalletCurrencyCode;
    if (destinationCurrency == null || destinationCurrency.isEmpty) return null;
    return parseAmountToMinor(destinationAmountInput, destinationCurrency);
  }

  /// Whether the transfer selects the same wallet as both source and destination.
  bool get isSameTransferWallet =>
      type == TransactionType.transfer &&
      walletId != null &&
      destinationWalletId != null &&
      walletId == destinationWalletId;

  /// Whether bill splitting actively applies to this draft.
  bool get isSplitActive => isSplit && type == TransactionType.expense;

  /// Parsed positive minor-unit share amounts aligned with [splitRows] (`null` for invalid or empty rows).
  List<int?> get parsedSplitAmountsMinor {
    final currency = walletCurrencyCode;
    if (currency == null || currency.isEmpty) {
      return List<int?>.filled(splitRows.length, null, growable: false);
    }
    return [for (final row in splitRows) parseAmountToMinor(row.amountInput, currency)];
  }

  /// Sum of all participant shares when every row has a valid positive amount, or `null` otherwise.
  int? get parsedOthersTotalMinor {
    if (!isSplitActive || splitRows.isEmpty) return null;
    final amounts = parsedSplitAmountsMinor;
    var sum = 0;
    for (final amount in amounts) {
      if (amount == null) return null;
      sum += amount;
    }
    return sum;
  }

  /// User's remaining share (`total - sum(others)`) when total and all participant amounts are valid.
  int? get parsedMyShareMinor {
    final total = parsedAmountMinor;
    final others = parsedOthersTotalMinor;
    if (total == null || others == null) return null;
    return total - others;
  }

  /// Whether two or more split rows select the same contact.
  bool get hasDuplicateSplitContacts {
    final seen = <String>{};
    for (final row in splitRows) {
      final contactId = row.contactId;
      if (contactId == null || contactId.isEmpty) continue;
      if (!seen.add(contactId)) return true;
    }
    return false;
  }

  /// Whether every split row has a selected contact and a valid positive share amount.
  bool get hasCompleteSplitRows {
    if (splitRows.isEmpty) return false;
    final amounts = parsedSplitAmountsMinor;
    for (var i = 0; i < splitRows.length; i++) {
      final contactId = splitRows[i].contactId;
      if (contactId == null || contactId.isEmpty || amounts[i] == null) {
        return false;
      }
    }
    return true;
  }

  /// Trimmed transaction description, or `null` when empty.
  String? get normalizedDescription {
    final trimmed = description.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Resolved title used for linked receivable debts when splitting, truncated to [maxSplitTitleLength].
  String? get resolvedSplitTitle {
    final raw = normalizedDescription ?? fallbackSplitTitle?.trim();
    if (raw == null || raw.isEmpty) return null;
    return raw.length <= maxSplitTitleLength ? raw : raw.substring(0, maxSplitTitleLength);
  }

  /// Whether [isSplitActive] satisfies all participant, uniqueness, title, and positive user-share rules.
  bool get isSplitValid {
    if (!isSplitActive) return true;
    if (!hasCompleteSplitRows || hasDuplicateSplitContacts) return false;
    final myShare = parsedMyShareMinor;
    if (myShare == null || myShare <= 0) return false;
    return resolvedSplitTitle != null;
  }

  /// Whether [normalizedDescription] exceeds [maxDescriptionLength].
  bool get isDescriptionTooLong => (normalizedDescription?.length ?? 0) > maxDescriptionLength;

  /// Whether an event reminder actively applies to this draft (`expense` only).
  bool get isReminderActive => hasReminder && type == TransactionType.expense;

  /// Trimmed custom reminder title, or `null` when empty.
  String? get normalizedReminderTitle {
    final trimmed = reminderTitle.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Whether [normalizedReminderTitle] exceeds [maxReminderTitleLength].
  bool get isReminderTitleTooLong => (normalizedReminderTitle?.length ?? 0) > maxReminderTitleLength;

  /// Resolved reminder title using [normalizedReminderTitle], falling back to [normalizedDescription] or category name.
  String? get resolvedReminderTitle {
    final raw = normalizedReminderTitle ?? normalizedDescription ?? fallbackSplitTitle?.trim();
    if (raw == null || raw.isEmpty) return null;
    return raw.length <= maxReminderTitleLength ? raw : raw.substring(0, maxReminderTitleLength);
  }

  /// Whether [isReminderActive] satisfies date and title validation rules.
  bool get isReminderValid {
    if (!isReminderActive) return true;
    if (isReminderTitleTooLong) return false;
    return reminderAt != null && resolvedReminderTitle != null;
  }

  /// Trimmed note string, or `null` when empty.
  String? get normalizedNote {
    final trimmed = note.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Builds a validated [TransactionFormResult], or returns `null` when any rule is violated.
  TransactionFormResult? toResult() {
    if (isDescriptionTooLong || !isReminderValid) return null;
    final resolvedWalletId = walletId;
    final resolvedWalletCurrency = walletCurrencyCode?.toUpperCase();
    final amountMinor = parsedAmountMinor;
    final exchangeRate = parsedExchangeRate;

    if (ledgerId.trim().isEmpty ||
        resolvedWalletId == null ||
        resolvedWalletId.isEmpty ||
        resolvedWalletCurrency == null ||
        resolvedWalletCurrency.isEmpty ||
        amountMinor == null ||
        exchangeRate == null) {
      return null;
    }

    if (type == TransactionType.transfer) {
      final baseAmountMinor = computeBaseAmountMinor(
        amountMinor: amountMinor,
        sourceCurrencyCode: resolvedWalletCurrency,
        baseCurrencyCode: ledgerBaseCurrencyCode,
        exchangeRate: exchangeRate,
      );
      final resolvedDestId = destinationWalletId;
      final resolvedDestCurrency = destinationWalletCurrencyCode?.toUpperCase();
      final destAmountMinor = parsedDestinationAmountMinor;
      if (resolvedDestId == null ||
          resolvedDestId.isEmpty ||
          resolvedDestId == resolvedWalletId ||
          resolvedDestCurrency == null ||
          resolvedDestCurrency.isEmpty ||
          destAmountMinor == null) {
        return null;
      }
      return TransactionFormResult(
        ledgerId: ledgerId,
        type: type,
        transactedAt: transactedAt,
        incurredAt: transactedAt,
        walletId: resolvedWalletId,
        amountMinor: amountMinor,
        currencyCode: resolvedWalletCurrency,
        exchangeRate: exchangeRate,
        baseAmountMinor: baseAmountMinor,
        destinationWalletId: resolvedDestId,
        destinationAmountMinor: destAmountMinor,
        destinationCurrencyCode: resolvedDestCurrency,
        description: normalizedDescription,
        note: normalizedNote,
      );
    }

    final resolvedCategoryId = categoryId;
    if (resolvedCategoryId == null || resolvedCategoryId.isEmpty) {
      return null;
    }

    if (createLendingDebt && type == TransactionType.expense) {
      final baseAmountMinor = computeBaseAmountMinor(
        amountMinor: amountMinor,
        sourceCurrencyCode: resolvedWalletCurrency,
        baseCurrencyCode: ledgerBaseCurrencyCode,
        exchangeRate: exchangeRate,
      );
      final rawTitle = normalizedDescription ?? fallbackSplitTitle?.trim() ?? '';
      final resolvedTitle = rawTitle.length > maxSplitTitleLength
          ? rawTitle.substring(0, maxSplitTitleLength).trim()
          : rawTitle;
      final singleContactIds = _normalizedContactIds.take(1).toList(growable: false);

      return TransactionFormResult(
        ledgerId: ledgerId,
        type: type,
        transactedAt: transactedAt,
        incurredAt: transactedAt,
        walletId: resolvedWalletId,
        amountMinor: amountMinor,
        currencyCode: resolvedWalletCurrency,
        exchangeRate: exchangeRate,
        baseAmountMinor: baseAmountMinor,
        categoryId: resolvedCategoryId,
        description: normalizedDescription,
        note: normalizedNote,
        contactIds: singleContactIds,
        createLendingDebt: true,
        lendingTitle: resolvedTitle.isEmpty ? 'Cho vay' : resolvedTitle,
      );
    }

    if (isSplitActive) {
      if (!isSplitValid) return null;
      final myShareMinor = parsedMyShareMinor!;
      final parsedAmounts = parsedSplitAmountsMinor;
      final myBaseAmountMinor = computeBaseAmountMinor(
        amountMinor: myShareMinor,
        sourceCurrencyCode: resolvedWalletCurrency,
        baseCurrencyCode: ledgerBaseCurrencyCode,
        exchangeRate: exchangeRate,
      );
      final shares = [
        for (var i = 0; i < splitRows.length; i++)
          TransactionSplitShareResult(
            contactId: splitRows[i].contactId!,
            amountMinor: parsedAmounts[i]!,
            baseAmountMinor: computeBaseAmountMinor(
              amountMinor: parsedAmounts[i]!,
              sourceCurrencyCode: resolvedWalletCurrency,
              baseCurrencyCode: ledgerBaseCurrencyCode,
              exchangeRate: exchangeRate,
            ),
          ),
      ];

      return TransactionFormResult(
        ledgerId: ledgerId,
        type: type,
        transactedAt: transactedAt,
        incurredAt: incurredAt,
        walletId: resolvedWalletId,
        amountMinor: myShareMinor,
        currencyCode: resolvedWalletCurrency,
        exchangeRate: exchangeRate,
        baseAmountMinor: myBaseAmountMinor,
        categoryId: resolvedCategoryId,
        description: normalizedDescription,
        note: normalizedNote,
        initiallyWasSplit: initiallyWasSplit,
        splitShares: shares,
        splitTitle: resolvedSplitTitle,
        contactIds: _normalizedContactIds,
        reminderAt: isReminderActive ? reminderAt : null,
        reminderTitle: isReminderActive ? resolvedReminderTitle : null,
      );
    }

    final baseAmountMinor = computeBaseAmountMinor(
      amountMinor: amountMinor,
      sourceCurrencyCode: resolvedWalletCurrency,
      baseCurrencyCode: ledgerBaseCurrencyCode,
      exchangeRate: exchangeRate,
    );

    return TransactionFormResult(
      ledgerId: ledgerId,
      type: type,
      transactedAt: transactedAt,
      incurredAt: incurredAt,
      walletId: resolvedWalletId,
      amountMinor: amountMinor,
      currencyCode: resolvedWalletCurrency,
      exchangeRate: exchangeRate,
      baseAmountMinor: baseAmountMinor,
      categoryId: resolvedCategoryId,
      description: normalizedDescription,
      note: normalizedNote,
      initiallyWasSplit: initiallyWasSplit,
      contactIds: _normalizedContactIds,
      reminderAt: isReminderActive ? reminderAt : null,
      reminderTitle: isReminderActive ? resolvedReminderTitle : null,
    );
  }

  /// Trims and deduplicates [contactIds] for `expense` and `income` entries.
  List<String> get _normalizedContactIds {
    if (type != TransactionType.expense && type != TransactionType.income) {
      return const <String>[];
    }
    return contactIds.map((id) => id.trim()).where((id) => id.isNotEmpty).toSet().toList(growable: false);
  }
}

/// Validated submission payload returned when the user confirms the transaction form dialog.
class TransactionFormResult {
  /// Creates a validated transaction form result.
  const TransactionFormResult({
    required this.ledgerId,
    required this.type,
    required this.transactedAt,
    required this.incurredAt,
    required this.walletId,
    required this.amountMinor,
    required this.currencyCode,
    required this.exchangeRate,
    required this.baseAmountMinor,
    this.categoryId,
    this.destinationWalletId,
    this.destinationAmountMinor,
    this.destinationCurrencyCode,
    this.description,
    this.note,
    this.initiallyWasSplit = false,
    this.splitShares = const <TransactionSplitShareResult>[],
    this.splitTitle,
    this.contactIds = const <String>[],
    this.reminderAt,
    this.reminderTitle,
    this.createLendingDebt = false,
    this.lendingTitle,
  });

  /// Owning ledger identifier.
  final String ledgerId;

  /// Transaction direction.
  final TransactionType type;

  /// Cash-basis transaction timestamp.
  final DateTime transactedAt;

  /// Accrual-basis incurred timestamp.
  final DateTime incurredAt;

  /// Source wallet identifier.
  final String walletId;

  /// Positive amount in minor units of [currencyCode] (user's own share when [splitShares] is non-empty).
  final int amountMinor;

  /// Source wallet ISO 4217 currency code.
  final String currencyCode;

  /// Snapshot exchange rate to the ledger base currency.
  final double exchangeRate;

  /// Positive amount converted to minor units of the ledger base currency.
  final int baseAmountMinor;

  /// Selected category identifier for `expense` and `income` entries.
  final String? categoryId;

  /// Selected destination wallet identifier for `transfer` entries.
  final String? destinationWalletId;

  /// Positive received amount in minor units for `transfer` entries.
  final int? destinationAmountMinor;

  /// Destination wallet ISO 4217 currency code for `transfer` entries.
  final String? destinationCurrencyCode;

  /// Optional trimmed human-readable description.
  final String? description;

  /// Optional trimmed note.
  final String? note;

  /// Whether the edited expense originally belonged to a split bill before this edit.
  final bool initiallyWasSplit;

  /// Counterparty shares when creating or updating a split-bill expense.
  final List<TransactionSplitShareResult> splitShares;

  /// Resolved title used for linked receivable debts when [splitShares] is non-empty.
  final String? splitTitle;

  /// Optional contact IDs tagged on this `expense` or `income` transaction.
  final List<String> contactIds;

  /// Optional scheduled event reminder date attached to this `expense` transaction.
  final DateTime? reminderAt;

  /// Optional resolved event reminder title attached to this `expense` transaction.
  final String? reminderTitle;

  /// Whether this submission should create a receivable loan (`create_debt` RPC) instead of a plain expense.
  final bool createLendingDebt;

  /// Resolved title for the automatically created receivable loan when [createLendingDebt] is `true`.
  final String? lendingTitle;

  /// Whether this submission targets the atomic split-expense RPCs.
  bool get requiresSplitRpc => splitShares.isNotEmpty || initiallyWasSplit;
}
