part of 'reminder_api_client.dart';

/// Serialized embedded transaction summary returned alongside a reminder row.
@freezed
abstract class ReminderTransactionSummaryDto with _$ReminderTransactionSummaryDto {
  /// Creates an embedded transaction summary DTO.
  const factory ReminderTransactionSummaryDto({
    /// Positive transaction amount in minor units.
    @JsonKey(name: 'amount_minor') required int amountMinor,

    /// Three-letter ISO 4217 currency code.
    @JsonKey(name: 'currency_code') required String currencyCode,

    /// Owning ledger UUID.
    @JsonKey(name: 'ledger_id') required String ledgerId,

    /// Optional category UUID.
    @JsonKey(name: 'category_id') String? categoryId,
  }) = _ReminderTransactionSummaryDto;

  /// Decodes a [ReminderTransactionSummaryDto] from a JSON map.
  factory ReminderTransactionSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$ReminderTransactionSummaryDtoFromJson(json);
}

/// Serialized reminder row returned by Supabase PostgREST.
@freezed
abstract class ReminderDto with _$ReminderDto {
  /// Creates a reminder DTO matching `public.reminders` columns.
  const factory ReminderDto({
    /// Unique reminder UUID.
    required String id,

    /// Firebase Auth UID of the owner.
    @JsonKey(name: 'owner_id') required String ownerId,

    /// Short human-readable event title.
    required String title,

    /// Scheduled event reminder timestamp.
    @JsonKey(name: 'remind_at') required DateTime remindAt,

    /// Backend reminder status code (`pending` or `completed`).
    required String status,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Last update timestamp.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Optional linked expense transaction UUID.
    @JsonKey(name: 'transaction_id') String? transactionId,

    /// Optional completion timestamp.
    @JsonKey(name: 'completed_at') DateTime? completedAt,

    /// Optional free-form user note.
    String? note,

    /// Optional embedded summary of the linked transaction.
    @JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction) ReminderTransactionSummaryDto? transaction,
  }) = _ReminderDto;

  /// Decodes a [ReminderDto] from a JSON map.
  factory ReminderDto.fromJson(Map<String, dynamic> json) => _$ReminderDtoFromJson(json);
}

/// Domain mapping helpers for [ReminderDto].
extension ReminderDtoX on ReminderDto {
  /// Converts this API response to its domain [Reminder] representation.
  Reminder toDomain() {
    return Reminder(
      id: id,
      ownerId: ownerId,
      transactionId: transactionId,
      title: title,
      remindAt: remindAt,
      status: parseReminderStatus(status),
      completedAt: completedAt,
      note: note,
      createdAt: createdAt,
      updatedAt: updatedAt,
      transactionAmountMinor: transaction?.amountMinor,
      transactionCurrencyCode: transaction?.currencyCode,
      transactionCategoryId: transaction?.categoryId,
      transactionLedgerId: transaction?.ledgerId,
    );
  }
}

/// Encodes a domain [ReminderStatus] into its backend code string.
String encodeReminderStatus(ReminderStatus status) {
  return switch (status) {
    ReminderStatus.pending => 'pending',
    ReminderStatus.completed => 'completed',
  };
}

/// Converts a backend reminder status code to [ReminderStatus].
ReminderStatus parseReminderStatus(String raw) {
  return switch (raw) {
    'pending' => ReminderStatus.pending,
    'completed' => ReminderStatus.completed,
    _ => throw FormatException('Unknown reminder status: $raw'),
  };
}

/// Parses an embedded PostgREST `transactions(...)` relation into a [ReminderTransactionSummaryDto].
ReminderTransactionSummaryDto? _parseEmbeddedTransaction(Object? raw) {
  if (raw is Map) {
    return ReminderTransactionSummaryDto.fromJson(Map<String, dynamic>.from(raw));
  }
  return null;
}
