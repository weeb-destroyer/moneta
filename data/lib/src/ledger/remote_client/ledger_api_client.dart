import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'ledger_api_client.freezed.dart';
part 'ledger_api_client.g.dart';
part 'ledger_dto.dart';

/// Remote client for reading, creating, updating, duplicating, and bootstrapping ledgers in Supabase.
class LedgerApiClient extends RemoteClient {
  /// Supabase table storing user ledgers.
  static const _ledgersTable = 'ledgers';

  /// Supabase RPC that idempotently creates a default personal ledger with starter data.
  static const _bootstrapRpc = 'bootstrap_personal_ledger';

  /// Supabase RPC that creates a new ledger with starter wallets and categories.
  static const _createRpc = 'create_ledger';

  /// Supabase RPC that duplicates a ledger's active wallets (zero balance) and category hierarchy.
  static const _duplicateRpc = 'duplicate_ledger';

  /// Supabase RPC that deletes a ledger and its dependent rows while preserving at least one ledger.
  static const _deleteRpc = 'delete_ledger';

  /// PostgREST select projection including embedded transaction and active category counts.
  static const _selectWithCounts = '*, transactions(count), categories(count)';

  /// Embedded filter column excluding archived categories from the count aggregate.
  static const _categoriesArchivedColumn = 'categories.is_archived';

  /// Column identifying a ledger row.
  static const _idColumn = 'id';

  /// Column storing the ledger display name.
  static const _nameColumn = 'name';

  /// Column storing the ISO 4217 base currency code.
  static const _baseCurrencyCodeColumn = 'base_currency_code';

  /// Column used to order ledgers chronologically.
  static const _createdAtColumn = 'created_at';

  /// Creates a ledger API client backed by the shared Supabase [client].
  const LedgerApiClient(super.client);

  /// Calls the `bootstrap_personal_ledger` RPC and returns the resulting ledger UUID.
  Future<String> bootstrapPersonalLedger({String? name, String? baseCurrencyCode}) => run(() async {
    final params = <String, dynamic>{'p_name': ?name, 'p_base_currency_code': ?baseCurrencyCode};
    final result = await client.rpc<dynamic>(_bootstrapRpc, params: params.isEmpty ? null : params);
    return result as String;
  });

  /// Returns all ledgers visible to the authenticated user with embedded transaction and category counts.
  Future<List<LedgerDto>> getAll() => run(() async {
    final rows = await client
        .from(_ledgersTable)
        .select(_selectWithCounts)
        .eq(_categoriesArchivedColumn, false)
        .order(_createdAtColumn, ascending: true);
    return rows.map(LedgerDto.fromJson).toList(growable: false);
  });

  /// Creates a new ledger via the `create_ledger` RPC and returns the created row.
  Future<LedgerDto> create({required String name, required String baseCurrencyCode}) => run(() async {
    final ledgerId =
        await client.rpc<dynamic>(
              _createRpc,
              params: <String, dynamic>{
                'p_name': name.trim(),
                'p_base_currency_code': baseCurrencyCode.trim().toUpperCase(),
              },
            )
            as String;
    final row = await client
        .from(_ledgersTable)
        .select(_selectWithCounts)
        .eq(_categoriesArchivedColumn, false)
        .eq(_idColumn, ledgerId)
        .single();
    return LedgerDto.fromJson(row);
  });

  /// Updates an existing ledger's name and base currency code and returns the updated row.
  Future<LedgerDto> update({required String id, required String name, required String baseCurrencyCode}) =>
      run(() async {
        final row = await client
            .from(_ledgersTable)
            .update(<String, dynamic>{
              _nameColumn: name.trim(),
              _baseCurrencyCodeColumn: baseCurrencyCode.trim().toUpperCase(),
            })
            .eq(_idColumn, id)
            .eq(_categoriesArchivedColumn, false)
            .select(_selectWithCounts)
            .single();
        return LedgerDto.fromJson(row);
      });

  /// Duplicates an existing ledger via the `duplicate_ledger` RPC and returns the new row.
  Future<LedgerDto> duplicate({
    required String sourceLedgerId,
    required String name,
    required String baseCurrencyCode,
  }) => run(() async {
    final ledgerId =
        await client.rpc<dynamic>(
              _duplicateRpc,
              params: <String, dynamic>{
                'p_source_ledger_id': sourceLedgerId,
                'p_name': name.trim(),
                'p_base_currency_code': baseCurrencyCode.trim().toUpperCase(),
              },
            )
            as String;
    final row = await client
        .from(_ledgersTable)
        .select(_selectWithCounts)
        .eq(_categoriesArchivedColumn, false)
        .eq(_idColumn, ledgerId)
        .single();
    return LedgerDto.fromJson(row);
  });

  /// Deletes the ledger identified by [id] via the `delete_ledger` RPC.
  Future<void> delete(String id) => run(() async {
    await client.rpc<dynamic>(_deleteRpc, params: <String, dynamic>{'p_ledger_id': id});
  });
}
