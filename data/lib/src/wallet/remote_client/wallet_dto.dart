part of 'wallet_api_client.dart';

/// Serialized wallet row returned by Supabase PostgREST.
@freezed
abstract class WalletDto with _$WalletDto {
  /// Creates a wallet DTO matching `public.wallets` columns.
  const factory WalletDto({
    /// Unique wallet UUID.
    required String id,

    /// Owning ledger UUID.
    @JsonKey(name: 'ledger_id') required String ledgerId,

    /// Human-readable wallet name.
    required String name,

    /// Backend wallet type code (`cash`, `bank`, `e_wallet`, `credit_card`, `savings`).
    required String type,

    /// Three-letter ISO 4217 currency code.
    @JsonKey(name: 'currency_code') required String currencyCode,

    /// Initial balance in minor units.
    @JsonKey(name: 'opening_balance_minor') required int openingBalanceMinor,

    /// Current synchronized balance in minor units.
    @JsonKey(name: 'current_balance_minor') required int currentBalanceMinor,

    /// Display sort order.
    @JsonKey(name: 'sort_order') required int sortOrder,

    /// Whether this wallet is archived.
    @JsonKey(name: 'is_archived') required bool isArchived,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Last update timestamp.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Optional UI icon token.
    String? icon,

    /// Optional hex display color.
    String? color,
  }) = _WalletDto;

  /// Decodes a [WalletDto] from a JSON map.
  factory WalletDto.fromJson(Map<String, dynamic> json) => _$WalletDtoFromJson(json);
}

/// Domain mapping helpers for [WalletDto].
extension WalletDtoX on WalletDto {
  /// Converts this API response to its domain [Wallet] representation.
  Wallet toDomain() {
    return Wallet(
      id: id,
      ledgerId: ledgerId,
      name: name,
      type: _parseWalletType(type),
      currencyCode: currencyCode,
      openingBalanceMinor: openingBalanceMinor,
      currentBalanceMinor: currentBalanceMinor,
      icon: icon,
      color: color,
      sortOrder: sortOrder,
      isArchived: isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Converts a backend wallet type code to [WalletType].
WalletType _parseWalletType(String raw) {
  return switch (raw) {
    'cash' => WalletType.cash,
    'bank' => WalletType.bank,
    'e_wallet' => WalletType.eWallet,
    'credit_card' => WalletType.creditCard,
    'savings' => WalletType.savings,
    _ => throw FormatException('Unknown wallet type: $raw'),
  };
}
