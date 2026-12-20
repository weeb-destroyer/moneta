part of 'ledger_api_client.dart';

/// Embedded PostgREST count entry returned by `transactions(count)`.
@freezed
abstract class TransactionCountDto with _$TransactionCountDto {
  /// Creates a transaction count wrapper.
  const factory TransactionCountDto({
    /// Aggregated number of related transactions.
    @Default(0) int count,
  }) = _TransactionCountDto;

  /// Decodes a [TransactionCountDto] from a JSON map.
  factory TransactionCountDto.fromJson(Map<String, dynamic> json) => _$TransactionCountDtoFromJson(json);
}

/// Serialized ledger row returned by Supabase PostgREST.
@freezed
abstract class LedgerDto with _$LedgerDto {
  /// Creates a ledger DTO matching `public.ledgers` columns.
  const factory LedgerDto({
    /// Unique ledger UUID.
    required String id,

    /// Owner's Firebase Auth UID.
    @JsonKey(name: 'owner_id') required String ownerId,

    /// Display name of the ledger.
    required String name,

    /// Three-letter ISO 4217 base currency code.
    @JsonKey(name: 'base_currency_code') required String baseCurrencyCode,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Last update timestamp.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Embedded PostgREST aggregate list for related transactions.
    @Default(<TransactionCountDto>[]) List<TransactionCountDto> transactions,

    /// Embedded PostgREST aggregate list for related active categories.
    @Default(<TransactionCountDto>[]) List<TransactionCountDto> categories,
  }) = _LedgerDto;

  /// Decodes a [LedgerDto] from a JSON map.
  factory LedgerDto.fromJson(Map<String, dynamic> json) => _$LedgerDtoFromJson(json);
}

/// Domain mapping helpers for [LedgerDto].
extension LedgerDtoX on LedgerDto {
  /// Converts this API response to its domain [Ledger] representation.
  Ledger toDomain() {
    final transactionTotal = transactions.isEmpty ? 0 : transactions.first.count;
    final categoryTotal = categories.isEmpty ? 0 : categories.first.count;
    return Ledger(
      id: id,
      ownerId: ownerId,
      name: name,
      baseCurrencyCode: baseCurrencyCode,
      createdAt: createdAt,
      updatedAt: updatedAt,
      transactionCount: transactionTotal,
      categoryCount: categoryTotal,
    );
  }
}
