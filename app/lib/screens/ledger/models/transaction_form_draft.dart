import 'package:domain_shared/domain_shared.dart';

import '../../../models/models.dart';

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
  });

  /// Maximum allowed character count for [description] after trimming.
  static const int maxDescriptionLength = 200;

  /// Owning ledger identifier.
  final String ledgerId;

  /// Base currency code of the owning ledger.
  final String ledgerBaseCurrencyCode;

  /// Selected transaction direction.
  final TransactionType type;

  /// Raw amount string entered by the user for the source wallet.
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

  /// Parsed positive minor-unit amount for the source wallet, or `null` when invalid.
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

  /// Trimmed transaction description, or `null` when empty.
  String? get normalizedDescription {
    final trimmed = description.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Whether [normalizedDescription] exceeds [maxDescriptionLength].
  bool get isDescriptionTooLong => (normalizedDescription?.length ?? 0) > maxDescriptionLength;

  /// Trimmed note string, or `null` when empty.
  String? get normalizedNote {
    final trimmed = note.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Builds a validated [TransactionFormResult], or returns `null` when any rule is violated.
  TransactionFormResult? toResult() {
    if (isDescriptionTooLong) return null;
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

    final baseAmountMinor = computeBaseAmountMinor(
      amountMinor: amountMinor,
      sourceCurrencyCode: resolvedWalletCurrency,
      baseCurrencyCode: ledgerBaseCurrencyCode,
      exchangeRate: exchangeRate,
    );

    if (type == TransactionType.transfer) {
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
    );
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

  /// Positive amount in minor units of [currencyCode].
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
}
