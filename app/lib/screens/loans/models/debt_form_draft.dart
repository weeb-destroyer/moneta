import 'package:domain_shared/domain_shared.dart';

/// Operation mode controlling labels and editable fields in the debt form dialog.
enum DebtFormMode {
  /// Creates a new receivable or payable debt.
  create,

  /// Edits metadata (title, due date, note) on an existing debt.
  edit,
}

/// Editable draft used to validate input inside the debt form dialog.
class DebtFormDraft {
  /// Creates a debt form draft.
  const DebtFormDraft({
    required this.contactId,
    required this.direction,
    required this.title,
    required this.currencyCode,
    required this.principalMinor,
    required this.issuedAt,
    required this.recordTransaction,
    this.dueAt,
    this.ledgerId,
    this.walletId,
    this.note,
  });

  /// Selected counterparty contact identifier.
  final String? contactId;

  /// Whether this debt is receivable (lent) or payable (borrowed).
  final DebtDirection direction;

  /// Raw title entered by the user.
  final String title;

  /// Selected currency code for legacy debts or copied from the chosen wallet.
  final String currencyCode;

  /// Parsed positive principal amount in minor units.
  final int? principalMinor;

  /// Date when the debt originated.
  final DateTime issuedAt;

  /// Optional expected due date.
  final DateTime? dueAt;

  /// Whether creating the debt should also record a wallet cash-flow transaction.
  final bool recordTransaction;

  /// Optional ledger identifier when [recordTransaction] is `true`.
  final String? ledgerId;

  /// Optional wallet identifier when [recordTransaction] is `true`.
  final String? walletId;

  /// Optional free-form note.
  final String? note;

  /// Trimmed title value.
  String get normalizedTitle => title.trim();

  /// Trimmed note value, or `null` when empty.
  String? get normalizedNote {
    final trimmed = note?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  /// Uppercased ISO 4217 currency code.
  String get normalizedCurrency => currencyCode.trim().toUpperCase();

  /// Whether the trimmed title is empty.
  bool get isTitleEmpty => normalizedTitle.isEmpty;

  /// Whether the trimmed title exceeds the 150-character database limit.
  bool get isTitleTooLong => normalizedTitle.length > 150;

  /// Whether the principal amount is missing or non-positive.
  bool get isAmountInvalid => principalMinor == null || principalMinor! <= 0;
}

/// Validated submission result popped by the debt form dialog.
class DebtFormResult {
  /// Creates a validated debt form result.
  const DebtFormResult({
    required this.contactId,
    required this.direction,
    required this.title,
    required this.currencyCode,
    required this.principalMinor,
    required this.issuedAt,
    required this.recordTransaction,
    this.dueAt,
    this.ledgerId,
    this.walletId,
    this.note,
  });

  /// Selected counterparty contact identifier.
  final String contactId;

  /// Debt direction (`receivable` or `payable`).
  final DebtDirection direction;

  /// Trimmed title.
  final String title;

  /// Uppercased currency code.
  final String currencyCode;

  /// Positive principal amount in minor units.
  final int principalMinor;

  /// Date when the debt originated.
  final DateTime issuedAt;

  /// Optional expected due date.
  final DateTime? dueAt;

  /// Whether a `lend`/`borrow` transaction should be recorded.
  final bool recordTransaction;

  /// Ledger identifier when [recordTransaction] is `true`.
  final String? ledgerId;

  /// Wallet identifier when [recordTransaction] is `true`.
  final String? walletId;

  /// Optional trimmed note.
  final String? note;
}
