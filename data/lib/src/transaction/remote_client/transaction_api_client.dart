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

  /// Accrual-basis timestamp column used for chronological ordering and range filtering.
  static const _incurredAtColumn = 'incurred_at';

  /// Primary key column used as a deterministic tie-breaker when timestamps match.
  static const _idColumn = 'id';

  /// Creates a transaction API client backed by the shared Supabase [client].
  const TransactionApiClient(super.client);

  /// Maps [dateBasis] to its corresponding Supabase timestamp column name.
  String _columnForDateBasis(TransactionDateBasis dateBasis) => switch (dateBasis) {
    TransactionDateBasis.transactedAt => _transactedAtColumn,
    TransactionDateBasis.incurredAt => _incurredAtColumn,
  };

  /// Returns transactions across all accessible ledgers whose [dateBasis] timestamp lies in `[startAt, endAt)`.
  Future<List<TransactionDto>> getAll({
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
  }) => run(() async {
    final dateColumn = _columnForDateBasis(dateBasis);
    final rows = await client
        .from(_transactionsTable)
        .select()
        .gte(dateColumn, startAt.toUtc().toIso8601String())
        .lt(dateColumn, endAt.toUtc().toIso8601String())
        .order(dateColumn, ascending: false)
        .order(_idColumn, ascending: false);
    return rows.map(TransactionDto.fromJson).toList(growable: false);
  });

  /// Returns transactions for [ledgerId] whose [dateBasis] timestamp lies in `[startAt, endAt)`.
  Future<List<TransactionDto>> getByLedgerId({
    required String ledgerId,
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
  }) => run(() async {
    final dateColumn = _columnForDateBasis(dateBasis);
    final rows = await client
        .from(_transactionsTable)
        .select()
        .eq(_ledgerIdColumn, ledgerId)
        .gte(dateColumn, startAt.toUtc().toIso8601String())
        .lt(dateColumn, endAt.toUtc().toIso8601String())
        .order(dateColumn, ascending: false)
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
