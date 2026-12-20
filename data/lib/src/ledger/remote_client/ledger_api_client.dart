import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'ledger_api_client.freezed.dart';
part 'ledger_api_client.g.dart';
part 'ledger_dto.dart';

/// Remote client for reading and bootstrapping ledgers in Supabase.
class LedgerApiClient extends RemoteClient {
  /// Supabase table storing user ledgers.
  static const _ledgersTable = 'ledgers';

  /// Supabase RPC that idempotently creates a default personal ledger with starter data.
  static const _bootstrapRpc = 'bootstrap_personal_ledger';

  /// PostgREST select projection including embedded transaction count.
  static const _selectWithTransactionCount = '*, transactions(count)';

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

  /// Returns all ledgers visible to the authenticated user with embedded transaction counts.
  Future<List<LedgerDto>> getAll() => run(() async {
    final rows = await client
        .from(_ledgersTable)
        .select(_selectWithTransactionCount)
        .order(_createdAtColumn, ascending: true);
    return rows.map(LedgerDto.fromJson).toList(growable: false);
  });
}
