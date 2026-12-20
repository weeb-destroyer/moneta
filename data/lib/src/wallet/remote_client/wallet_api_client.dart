import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'wallet_api_client.freezed.dart';
part 'wallet_api_client.g.dart';
part 'wallet_dto.dart';

/// Remote client for reading ledger wallets from Supabase.
class WalletApiClient extends RemoteClient {
  /// Supabase table storing ledger wallets.
  static const _walletsTable = 'wallets';

  /// Column filtering wallets by owning ledger.
  static const _ledgerIdColumn = 'ledger_id';

  /// Column filtering archived wallets.
  static const _isArchivedColumn = 'is_archived';

  /// Primary display-order column.
  static const _sortOrderColumn = 'sort_order';

  /// Secondary tie-breaker column.
  static const _createdAtColumn = 'created_at';

  /// Creates a wallet API client backed by the shared Supabase [client].
  const WalletApiClient(super.client);

  /// Returns active wallets across all accessible ledgers ordered by display priority.
  Future<List<WalletDto>> getAll() => run(() async {
    final rows = await client
        .from(_walletsTable)
        .select()
        .eq(_isArchivedColumn, false)
        .order(_sortOrderColumn, ascending: true)
        .order(_createdAtColumn, ascending: true);
    return rows.map(WalletDto.fromJson).toList(growable: false);
  });

  /// Returns active wallets for [ledgerId] ordered by display priority.
  Future<List<WalletDto>> getByLedgerId(String ledgerId) => run(() async {
    final rows = await client
        .from(_walletsTable)
        .select()
        .eq(_ledgerIdColumn, ledgerId)
        .eq(_isArchivedColumn, false)
        .order(_sortOrderColumn, ascending: true)
        .order(_createdAtColumn, ascending: true);
    return rows.map(WalletDto.fromJson).toList(growable: false);
  });
}
