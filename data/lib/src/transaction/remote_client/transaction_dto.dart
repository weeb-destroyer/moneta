part of 'transaction_api_client.dart';

/// Serialized request payload for creating a row in `public.transactions`.
@freezed
abstract class TransactionCreateRequestDto with _$TransactionCreateRequestDto {
  /// Creates a transaction insert request DTO.
  const factory TransactionCreateRequestDto({
    /// Owning ledger UUID.
    @JsonKey(name: 'ledger_id') required String ledgerId,

    /// Backend transaction type code (`expense`, `income`, or `transfer`).
    required String type,

    /// Cash-basis timestamp serialized as UTC ISO 8601.
    @JsonKey(name: 'transacted_at') required String transactedAt,

    /// Accrual-basis timestamp serialized as UTC ISO 8601.
    @JsonKey(name: 'incurred_at') required String incurredAt,

    /// Source wallet UUID.
    @JsonKey(name: 'wallet_id') required String walletId,

    /// Positive transaction amount in minor units of [currencyCode].
    @JsonKey(name: 'amount_minor') required int amountMinor,

    /// Three-letter ISO 4217 currency code of the source wallet.
    @JsonKey(name: 'currency_code') required String currencyCode,

    /// Snapshot exchange rate to the ledger base currency.
    @JsonKey(name: 'exchange_rate') required double exchangeRate,

    /// Positive transaction amount in minor units of the ledger base currency.
    @JsonKey(name: 'base_amount_minor') required int baseAmountMinor,

    /// Category UUID for `expense` and `income` entries (`null` for `transfer`).
    @JsonKey(name: 'category_id') String? categoryId,

    /// Destination wallet UUID for `transfer` entries (`null` for `expense` and `income`).
    @JsonKey(name: 'destination_wallet_id') String? destinationWalletId,

    /// Positive received amount in minor units for `transfer` entries.
    @JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,

    /// Three-letter ISO 4217 currency code of the destination wallet for `transfer` entries.
    @JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode,

    /// Optional trimmed human-readable description.
    String? description,

    /// Optional trimmed free-form note.
    String? note,
  }) = _TransactionCreateRequestDto;

  /// Decodes a [TransactionCreateRequestDto] from a JSON map.
  factory TransactionCreateRequestDto.fromJson(Map<String, dynamic> json) =>
      _$TransactionCreateRequestDtoFromJson(json);
}

/// Serialized request payload for updating an existing row in `public.transactions`.
@freezed
abstract class TransactionUpdateRequestDto with _$TransactionUpdateRequestDto {
  /// Creates a transaction update request DTO.
  const factory TransactionUpdateRequestDto({
    /// Backend transaction type code (`expense`, `income`, or `transfer`).
    required String type,

    /// Cash-basis timestamp serialized as UTC ISO 8601.
    @JsonKey(name: 'transacted_at') required String transactedAt,

    /// Accrual-basis timestamp serialized as UTC ISO 8601.
    @JsonKey(name: 'incurred_at') required String incurredAt,

    /// Source wallet UUID.
    @JsonKey(name: 'wallet_id') required String walletId,

    /// Positive transaction amount in minor units of [currencyCode].
    @JsonKey(name: 'amount_minor') required int amountMinor,

    /// Three-letter ISO 4217 currency code of the source wallet.
    @JsonKey(name: 'currency_code') required String currencyCode,

    /// Snapshot exchange rate to the ledger base currency.
    @JsonKey(name: 'exchange_rate') required double exchangeRate,

    /// Positive transaction amount in minor units of the ledger base currency.
    @JsonKey(name: 'base_amount_minor') required int baseAmountMinor,

    /// Category UUID for `expense` and `income` entries (`null` for `transfer`).
    @JsonKey(name: 'category_id') String? categoryId,

    /// Destination wallet UUID for `transfer` entries (`null` for `expense` and `income`).
    @JsonKey(name: 'destination_wallet_id') String? destinationWalletId,

    /// Positive received amount in minor units for `transfer` entries.
    @JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,

    /// Three-letter ISO 4217 currency code of the destination wallet for `transfer` entries.
    @JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode,

    /// Optional trimmed human-readable description.
    String? description,

    /// Optional trimmed free-form note.
    String? note,
  }) = _TransactionUpdateRequestDto;

  /// Decodes a [TransactionUpdateRequestDto] from a JSON map.
  factory TransactionUpdateRequestDto.fromJson(Map<String, dynamic> json) =>
      _$TransactionUpdateRequestDtoFromJson(json);
}

/// Serialized transaction row returned by Supabase PostgREST.
@freezed
abstract class TransactionDto with _$TransactionDto {
  /// Creates a transaction DTO matching `public.transactions` columns.
  const factory TransactionDto({
    /// Unique transaction UUID.
    required String id,

    /// Owning ledger UUID.
    @JsonKey(name: 'ledger_id') required String ledgerId,

    /// Backend transaction type code (`expense`, `income`, or `transfer`).
    required String type,

    /// Cash-basis transaction timestamp.
    @JsonKey(name: 'transacted_at') required DateTime transactedAt,

    /// Accrual-basis transaction timestamp.
    @JsonKey(name: 'incurred_at') required DateTime incurredAt,

    /// Source wallet UUID.
    @JsonKey(name: 'wallet_id') required String walletId,

    /// Positive amount in minor units of [currencyCode].
    @JsonKey(name: 'amount_minor') required int amountMinor,

    /// Three-letter ISO 4217 currency code of the source wallet.
    @JsonKey(name: 'currency_code') required String currencyCode,

    /// Snapshot exchange rate from [currencyCode] to ledger base currency.
    @JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble) required double exchangeRate,

    /// Positive amount in minor units of the ledger's base currency.
    @JsonKey(name: 'base_amount_minor') required int baseAmountMinor,

    /// Firebase Auth UID of the creator.
    @JsonKey(name: 'created_by') required String createdBy,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Last update timestamp.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Optional category UUID for `expense` and `income` entries.
    @JsonKey(name: 'category_id') String? categoryId,

    /// Optional destination wallet UUID for `transfer` entries.
    @JsonKey(name: 'destination_wallet_id') String? destinationWalletId,

    /// Optional received minor-unit amount for `transfer` entries.
    @JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,

    /// Optional destination currency code for `transfer` entries.
    @JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode,

    /// Optional human-readable description.
    String? description,

    /// Optional user note.
    String? note,

    /// Optional grouping identifier linking related entries (such as principal and interest repayments).
    @JsonKey(name: 'group_id') String? groupId,

    /// Identifiers of contacts tagged on this transaction via `public.transaction_contacts`.
    @JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds) @Default(<String>[]) List<String> contactIds,

    /// Optional embedded event reminder attached to this `expense` transaction via `public.reminders`.
    @JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false)
    TransactionReminderDto? reminder,

    /// Optional embedded counterparty from `public.debts!origin_transaction_id` for `lend`/`borrow` entries.
    @JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false)
    TransactionDebtContactDto? originDebtContact,

    /// Optional embedded counterparty from `public.debt_settlements!transaction_id` for `repay_in`/`repay_out` entries.
    @JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)
    TransactionDebtContactDto? settlementDebtContact,

    /// Optional embedded counterparty from `public.debt_settlements!interest_transaction_id` for interest entries.
    @JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)
    TransactionDebtContactDto? settlementInterestDebtContact,
  }) = _TransactionDto;

  /// Decodes a [TransactionDto] from a JSON map.
  factory TransactionDto.fromJson(Map<String, dynamic> json) => _$TransactionDtoFromJson(json);
}

/// Domain mapping helpers for [TransactionDto].
extension TransactionDtoX on TransactionDto {
  /// Converts this API response to its domain [Transaction] representation.
  Transaction toDomain() {
    final debtContact = originDebtContact ?? settlementDebtContact ?? settlementInterestDebtContact;
    return Transaction(
      id: id,
      ledgerId: ledgerId,
      type: _parseTransactionType(type),
      transactedAt: transactedAt,
      incurredAt: incurredAt,
      walletId: walletId,
      amountMinor: amountMinor,
      currencyCode: currencyCode,
      exchangeRate: exchangeRate,
      baseAmountMinor: baseAmountMinor,
      categoryId: categoryId,
      destinationWalletId: destinationWalletId,
      destinationAmountMinor: destinationAmountMinor,
      destinationCurrencyCode: destinationCurrencyCode,
      description: description,
      note: note,
      groupId: groupId,
      contactIds: contactIds,
      debtContactId: debtContact?.contactId,
      debtContactName: debtContact?.contactName,
      reminderAt: reminder?.remindAt,
      reminderTitle: reminder?.title,
      reminderStatus: reminder?.status,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Encodes a domain [TransactionType] into its backend code string.
String encodeTransactionType(TransactionType type) {
  return switch (type) {
    TransactionType.expense => 'expense',
    TransactionType.income => 'income',
    TransactionType.transfer => 'transfer',
    TransactionType.lend => 'lend',
    TransactionType.borrow => 'borrow',
    TransactionType.repayIn => 'repay_in',
    TransactionType.repayOut => 'repay_out',
  };
}

/// Converts a backend transaction type code to [TransactionType].
TransactionType _parseTransactionType(String raw) {
  return switch (raw) {
    'expense' => TransactionType.expense,
    'income' => TransactionType.income,
    'transfer' => TransactionType.transfer,
    'lend' => TransactionType.lend,
    'borrow' => TransactionType.borrow,
    'repay_in' => TransactionType.repayIn,
    'repay_out' => TransactionType.repayOut,
    _ => throw FormatException('Unknown transaction type: $raw'),
  };
}

/// Parses a PostgreSQL `numeric` JSON value (encoded as `num` or `String`) into a [double].
double _parseNumericDouble(Object? raw) {
  if (raw is num) return raw.toDouble();
  if (raw is String) {
    final parsed = double.tryParse(raw);
    if (parsed != null) return parsed;
  }
  throw FormatException('Invalid numeric exchange_rate value: $raw');
}

/// Extracts tagged `contact_id` strings from embedded `transaction_contacts(contact_id)` JSON rows.
List<String> _parseContactIds(Object? raw) {
  if (raw is! List) return const <String>[];
  final ids = <String>[];
  for (final item in raw) {
    if (item is Map) {
      final contactId = item['contact_id'];
      if (contactId is String && contactId.isNotEmpty) {
        ids.add(contactId);
      }
    } else if (item is String && item.isNotEmpty) {
      ids.add(item);
    }
  }
  return ids;
}

/// Embedded reminder snapshot parsed from `public.reminders(title, remind_at, status)` on a transaction row.
class TransactionReminderDto {
  /// Creates an embedded transaction reminder snapshot.
  const TransactionReminderDto({required this.title, required this.remindAt, required this.status});

  /// Event reminder title.
  final String title;

  /// Scheduled event reminder timestamp.
  final DateTime remindAt;

  /// Lifecycle status of the reminder.
  final ReminderStatus status;
}

/// Parses an embedded PostgREST `reminders(title, remind_at, status)` object or single-element list.
TransactionReminderDto? _parseEmbeddedReminder(Object? raw) {
  Map<dynamic, dynamic>? map;
  if (raw is Map) {
    map = raw;
  } else if (raw is List && raw.isNotEmpty && raw.first is Map) {
    map = raw.first as Map;
  }
  if (map == null) return null;
  final title = map['title'];
  final remindAtRaw = map['remind_at'];
  final statusRaw = map['status'];
  if (title is! String || remindAtRaw is! String) return null;
  final remindAt = DateTime.tryParse(remindAtRaw);
  if (remindAt == null) return null;
  final status = statusRaw == 'completed' ? ReminderStatus.completed : ReminderStatus.pending;
  return TransactionReminderDto(title: title, remindAt: remindAt, status: status);
}

/// Embedded debt counterparty snapshot parsed from linked `public.debts` or `public.debt_settlements` rows.
class TransactionDebtContactDto {
  /// Creates an embedded debt counterparty snapshot.
  const TransactionDebtContactDto({required this.contactId, required this.contactName});

  /// Linked counterparty contact UUID.
  final String contactId;

  /// Linked counterparty contact display name.
  final String contactName;
}

/// Extracts a [TransactionDebtContactDto] from a debt object containing `contact_id` and embedded `contact(name)`.
TransactionDebtContactDto? _parseDebtContactMap(Object? raw) {
  if (raw is! Map) return null;
  final contactId = raw['contact_id'];
  final contactRaw = raw['contact'];
  String? contactName;
  if (contactRaw is Map) {
    final name = contactRaw['name'];
    if (name is String && name.trim().isNotEmpty) {
      contactName = name.trim();
    }
  }
  if (contactId is! String || contactId.isEmpty || contactName == null) return null;
  return TransactionDebtContactDto(contactId: contactId, contactName: contactName);
}

/// Parses an embedded PostgREST `origin_debts:debts!origin_transaction_id(...)` object or list.
TransactionDebtContactDto? _parseOriginDebtContact(Object? raw) {
  if (raw is Map) return _parseDebtContactMap(raw);
  if (raw is List) {
    for (final item in raw) {
      final parsed = _parseDebtContactMap(item);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

/// Parses an embedded PostgREST `debt_settlements(debt:debts(contact_id, contact:contacts(name)))` object or list.
TransactionDebtContactDto? _parseSettlementDebtContact(Object? raw) {
  TransactionDebtContactDto? extractFromSettlement(Object? item) {
    if (item is! Map) return null;
    return _parseDebtContactMap(item['debt']);
  }

  if (raw is Map) return extractFromSettlement(raw);
  if (raw is List) {
    for (final item in raw) {
      final parsed = extractFromSettlement(item);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

/// Serialized participant row returned by the `get_split_expense_participants` RPC.
@freezed
abstract class SplitExpenseParticipantDto with _$SplitExpenseParticipantDto {
  /// Creates a split-expense participant DTO.
  const factory SplitExpenseParticipantDto({
    /// Linked receivable debt UUID.
    @JsonKey(name: 'debt_id') required String debtId,

    /// Counterparty contact UUID.
    @JsonKey(name: 'contact_id') required String contactId,

    /// Display name of the counterparty contact.
    @JsonKey(name: 'contact_name') required String contactName,

    /// Linked `lend` transaction UUID.
    @JsonKey(name: 'transaction_id') required String transactionId,

    /// Positive principal share amount in minor units.
    @JsonKey(name: 'amount_minor') required int amountMinor,

    /// Remaining unpaid principal in minor units.
    @JsonKey(name: 'remaining_minor') required int remainingMinor,

    /// Whether the linked receivable debt already has recorded settlements.
    @JsonKey(name: 'has_settlements') required bool hasSettlements,
  }) = _SplitExpenseParticipantDto;

  /// Decodes a [SplitExpenseParticipantDto] from a JSON map.
  factory SplitExpenseParticipantDto.fromJson(Map<String, dynamic> json) => _$SplitExpenseParticipantDtoFromJson(json);
}

/// Domain mapping helpers for [SplitExpenseParticipantDto].
extension SplitExpenseParticipantDtoX on SplitExpenseParticipantDto {
  /// Converts this RPC row to its domain [SplitExpenseParticipant] representation.
  SplitExpenseParticipant toDomain() {
    return SplitExpenseParticipant(
      debtId: debtId,
      contactId: contactId,
      contactName: contactName,
      transactionId: transactionId,
      amountMinor: amountMinor,
      remainingMinor: remainingMinor,
      hasSettlements: hasSettlements,
    );
  }
}
