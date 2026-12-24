import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';
import '../../ledger/remote_client/ledger_api_client.dart';

part 'wallet_api_client.freezed.dart';
part 'wallet_api_client.g.dart';
part 'wallet_dto.dart';

/// Remote client for reading, creating, updating, and deleting user-owned wallets in Supabase.
class WalletApiClient extends RemoteClient {
  /// Supabase table storing user wallets.
  static const _walletsTable = 'wallets';

  /// PostgREST select projection including embedded source and destination transaction counts.
  static const _selectWithTransactionCount =
      '*, source_transactions:transactions!transactions_wallet_id_fkey(count), '
      'destination_transactions:transactions!transactions_destination_wallet_id_fkey(count)';

  /// Column identifying a wallet row.
  static const _idColumn = 'id';

  /// Column storing the wallet display name.
  static const _nameColumn = 'name';

  /// Column storing the wallet classification code.
  static const _typeColumn = 'type';

  /// Column storing the ISO 4217 currency code.
  static const _currencyCodeColumn = 'currency_code';

  /// Column storing the opening balance in minor units.
  static const _openingBalanceMinorColumn = 'opening_balance_minor';

  /// Column storing the optional UI icon token.
  static const _iconColumn = 'icon';

  /// Column storing the optional hex display color.
  static const _colorColumn = 'color';

  /// Column filtering archived wallets.
  static const _isArchivedColumn = 'is_archived';

  /// Column indicating whether a wallet's balance is included in the total balance.
  static const _includeInTotalColumn = 'include_in_total';

  /// Primary display-order column.
  static const _sortOrderColumn = 'sort_order';

  /// Secondary tie-breaker column.
  static const _createdAtColumn = 'created_at';

  /// Creates a wallet API client backed by the shared Supabase [client].
  const WalletApiClient(super.client);

  /// Returns all active wallets owned by the signed-in user with embedded transaction counts.
  Future<List<WalletDto>> getAll() => run(() async {
    final rows = await client
        .from(_walletsTable)
        .select(_selectWithTransactionCount)
        .eq(_isArchivedColumn, false)
        .order(_sortOrderColumn, ascending: true)
        .order(_createdAtColumn, ascending: true);
    return rows.map(WalletDto.fromJson).toList(growable: false);
  });

  /// Creates a new wallet row for the signed-in user and returns the created DTO.
  Future<WalletDto> create({
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
    int? sortOrder,
  }) => run(() async {
    final payload = <String, dynamic>{
      _nameColumn: name.trim(),
      _typeColumn: _encodeWalletType(type),
      _currencyCodeColumn: currencyCode.trim().toUpperCase(),
      _openingBalanceMinorColumn: openingBalanceMinor,
      _includeInTotalColumn: includeInTotal,
      _iconColumn: _normalizeIcon(icon),
      _colorColumn: _normalizeColor(color),
      _sortOrderColumn: ?sortOrder,
    };
    final row = await client.from(_walletsTable).insert(payload).select(_selectWithTransactionCount).single();
    return WalletDto.fromJson(row);
  });

  /// Updates an existing wallet row identified by [id] and returns the updated DTO.
  Future<WalletDto> update({
    required String id,
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
  }) => run(() async {
    final row = await client
        .from(_walletsTable)
        .update(<String, dynamic>{
          _nameColumn: name.trim(),
          _typeColumn: _encodeWalletType(type),
          _currencyCodeColumn: currencyCode.trim().toUpperCase(),
          _openingBalanceMinorColumn: openingBalanceMinor,
          _includeInTotalColumn: includeInTotal,
          _iconColumn: _normalizeIcon(icon),
          _colorColumn: _normalizeColor(color),
        })
        .eq(_idColumn, id)
        .select(_selectWithTransactionCount)
        .single();
    return WalletDto.fromJson(row);
  });

  /// Permanently deletes the wallet row identified by [id].
  Future<void> delete(String id) => run(() async {
    await client.from(_walletsTable).delete().eq(_idColumn, id);
  });
}

/// Converts a [WalletType] enum value to its backend code string.
String _encodeWalletType(WalletType type) {
  return switch (type) {
    WalletType.cash => 'cash',
    WalletType.bank => 'bank',
    WalletType.eWallet => 'e_wallet',
    WalletType.creditCard => 'credit_card',
    WalletType.savings => 'savings',
  };
}

/// Trims an optional icon token, returning `null` when empty.
String? _normalizeIcon(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

/// Trims and uppercases an optional hex color token, returning `null` when empty.
String? _normalizeColor(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed.toUpperCase();
}
