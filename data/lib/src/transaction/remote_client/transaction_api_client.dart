import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'transaction_api_client.freezed.dart';
part 'transaction_api_client.g.dart';
part 'transaction_dto.dart';

/// Remote client for reading, creating, updating, and deleting ledger transactions in Supabase.
class TransactionApiClient extends RemoteClient {
  /// Supabase table storing ledger transactions.
  static const _transactionsTable = 'transactions';

  /// Column filtering transactions by owning ledger.
  static const _ledgerIdColumn = 'ledger_id';

  /// Cash-basis timestamp column used for chronological ordering and range filtering.
  static const _transactedAtColumn = 'transacted_at';

  /// Primary key column used as a deterministic tie-breaker when timestamps match.
  static const _idColumn = 'id';

  /// Creates a transaction API client backed by the shared Supabase [client].
  const TransactionApiClient(super.client);

  /// Returns transactions across all accessible ledgers whose `transacted_at` lies in `[startAt, endAt)`.
  Future<List<TransactionDto>> getAll({required DateTime startAt, required DateTime endAt}) => run(() async {
    final rows = await client
        .from(_transactionsTable)
        .select()
        .gte(_transactedAtColumn, startAt.toUtc().toIso8601String())
        .lt(_transactedAtColumn, endAt.toUtc().toIso8601String())
        .order(_transactedAtColumn, ascending: false)
        .order(_idColumn, ascending: false);
    return rows.map(TransactionDto.fromJson).toList(growable: false);
  });

  /// Returns transactions for [ledgerId] whose `transacted_at` lies in `[startAt, endAt)`.
  Future<List<TransactionDto>> getByLedgerId({
    required String ledgerId,
    required DateTime startAt,
    required DateTime endAt,
  }) => run(() async {
    final rows = await client
        .from(_transactionsTable)
        .select()
        .eq(_ledgerIdColumn, ledgerId)
        .gte(_transactedAtColumn, startAt.toUtc().toIso8601String())
        .lt(_transactedAtColumn, endAt.toUtc().toIso8601String())
        .order(_transactedAtColumn, ascending: false)
        .order(_idColumn, ascending: false);
    return rows.map(TransactionDto.fromJson).toList(growable: false);
  });

  /// Inserts a new transaction row from [request] and returns the created DTO.
  Future<TransactionDto> create(TransactionCreateRequestDto request) => run(() async {
    final row = await client.from(_transactionsTable).insert(request.toJson()).select().single();
    return TransactionDto.fromJson(row);
  });

  /// Updates an existing transaction row identified by [id] from [request] and returns the updated DTO.
  Future<TransactionDto> update({required String id, required TransactionUpdateRequestDto request}) => run(() async {
    final row = await client.from(_transactionsTable).update(request.toJson()).eq(_idColumn, id).select().single();
    return TransactionDto.fromJson(row);
  });

  /// Permanently deletes the transaction row identified by [id].
  Future<void> delete(String id) => run(() async {
    await client.from(_transactionsTable).delete().eq(_idColumn, id);
  });
}
