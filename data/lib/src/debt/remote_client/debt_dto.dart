part of 'debt_api_client.dart';

/// Serialized settlement row nested inside a `public.debts` response.
@freezed
abstract class DebtSettlementDto with _$DebtSettlementDto {
  /// Creates a debt settlement DTO matching `public.debt_settlements` columns.
  const factory DebtSettlementDto({
    /// Unique settlement UUID.
    required String id,

    /// Owning debt UUID.
    @JsonKey(name: 'debt_id') required String debtId,

    /// Positive principal amount settled in minor units.
    @JsonKey(name: 'principal_minor') required int principalMinor,

    /// Non-negative optional interest amount in minor units.
    @JsonKey(name: 'interest_minor') @Default(0) int interestMinor,

    /// Settlement timestamp.
    @JsonKey(name: 'settled_at') required DateTime settledAt,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Linked principal cash-flow transaction UUID, if wallet-tracked.
    @JsonKey(name: 'transaction_id') String? transactionId,

    /// Linked interest transaction UUID, if recorded.
    @JsonKey(name: 'interest_transaction_id') String? interestTransactionId,

    /// Optional free-form note.
    String? note,
  }) = _DebtSettlementDto;

  /// Decodes a [DebtSettlementDto] from a JSON map.
  factory DebtSettlementDto.fromJson(Map<String, dynamic> json) => _$DebtSettlementDtoFromJson(json);
}

/// Minimal origin-transaction projection embedded on [DebtDto].
@freezed
abstract class DebtOriginTransactionDto with _$DebtOriginTransactionDto {
  /// Creates an origin transaction projection DTO.
  const factory DebtOriginTransactionDto({
    /// Owning ledger UUID.
    @JsonKey(name: 'ledger_id') required String ledgerId,

    /// Source or destination wallet UUID.
    @JsonKey(name: 'wallet_id') required String walletId,
  }) = _DebtOriginTransactionDto;

  /// Decodes a [DebtOriginTransactionDto] from a JSON map.
  factory DebtOriginTransactionDto.fromJson(Map<String, dynamic> json) => _$DebtOriginTransactionDtoFromJson(json);
}

/// Serialized debt row returned by Supabase PostgREST with nested settlements.
@freezed
abstract class DebtDto with _$DebtDto {
  /// Creates a debt DTO matching `public.debts` columns.
  const factory DebtDto({
    /// Unique debt UUID.
    required String id,

    /// Firebase Auth UID of the owning user.
    @JsonKey(name: 'owner_id') required String ownerId,

    /// Linked counterparty contact UUID.
    @JsonKey(name: 'contact_id') required String contactId,

    /// Backend debt direction code (`receivable` or `payable`).
    required String direction,

    /// Human-readable short title describing the debt.
    required String title,

    /// Three-letter ISO 4217 currency code.
    @JsonKey(name: 'currency_code') required String currencyCode,

    /// Original positive principal amount in minor units.
    @JsonKey(name: 'principal_minor') required int principalMinor,

    /// Remaining unpaid principal amount in minor units.
    @JsonKey(name: 'remaining_minor') required int remainingMinor,

    /// Timestamp when the debt originated.
    @JsonKey(name: 'issued_at') required DateTime issuedAt,

    /// Derived status code (`open`, `partial`, or `settled`).
    required String status,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Last update timestamp.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Optional expected due date.
    @JsonKey(name: 'due_at') DateTime? dueAt,

    /// Optional linked origination transaction UUID.
    @JsonKey(name: 'origin_transaction_id') String? originTransactionId,

    /// Embedded origin transaction ledger/wallet projection returned by PostgREST.
    @JsonKey(name: 'origin_transaction') DebtOriginTransactionDto? originTransaction,

    /// Optional free-form note.
    String? note,

    /// Embedded settlement records returned by PostgREST.
    @JsonKey(name: 'debt_settlements') @Default(<DebtSettlementDto>[]) List<DebtSettlementDto> settlements,
  }) = _DebtDto;

  /// Decodes a [DebtDto] from a JSON map.
  factory DebtDto.fromJson(Map<String, dynamic> json) => _$DebtDtoFromJson(json);
}

/// Domain mapping helpers for [DebtSettlementDto].
extension DebtSettlementDtoX on DebtSettlementDto {
  /// Converts this settlement DTO to its domain [DebtSettlement] entity.
  DebtSettlement toDomain() {
    return DebtSettlement(
      id: id,
      debtId: debtId,
      principalMinor: principalMinor,
      interestMinor: interestMinor,
      settledAt: settledAt,
      transactionId: transactionId,
      interestTransactionId: interestTransactionId,
      note: note,
      createdAt: createdAt,
    );
  }
}

/// Domain mapping helpers for [DebtDto].
extension DebtDtoX on DebtDto {
  /// Converts this debt DTO to its domain [Debt] entity with settlements ordered newest first.
  Debt toDomain() {
    final sortedSettlements = settlements.map((item) => item.toDomain()).toList(growable: false)
      ..sort((a, b) {
        final dateComparison = b.settledAt.compareTo(a.settledAt);
        if (dateComparison != 0) return dateComparison;
        return b.id.compareTo(a.id);
      });
    return Debt(
      id: id,
      ownerId: ownerId,
      contactId: contactId,
      direction: _parseDebtDirection(direction),
      title: title,
      currencyCode: currencyCode,
      principalMinor: principalMinor,
      remainingMinor: remainingMinor,
      issuedAt: issuedAt,
      dueAt: dueAt,
      status: _parseDebtStatus(status),
      originTransactionId: originTransactionId,
      originLedgerId: originTransaction?.ledgerId,
      originWalletId: originTransaction?.walletId,
      note: note,
      createdAt: createdAt,
      updatedAt: updatedAt,
      settlements: sortedSettlements,
    );
  }
}

/// Encodes a domain [DebtDirection] into its backend code string.
String encodeDebtDirection(DebtDirection direction) {
  return switch (direction) {
    DebtDirection.receivable => 'receivable',
    DebtDirection.payable => 'payable',
  };
}

/// Converts a backend debt direction code to [DebtDirection].
DebtDirection _parseDebtDirection(String raw) {
  return switch (raw) {
    'receivable' => DebtDirection.receivable,
    'payable' => DebtDirection.payable,
    _ => throw FormatException('Unknown debt direction: $raw'),
  };
}

/// Converts a backend debt status code to [DebtStatus].
DebtStatus _parseDebtStatus(String raw) {
  return switch (raw) {
    'open' => DebtStatus.open,
    'partial' => DebtStatus.partial,
    'settled' => DebtStatus.settled,
    _ => throw FormatException('Unknown debt status: $raw'),
  };
}
