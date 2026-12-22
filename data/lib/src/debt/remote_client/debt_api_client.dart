import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'debt_api_client.freezed.dart';
part 'debt_api_client.g.dart';
part 'debt_dto.dart';

/// Remote client for reading, creating, settling, updating, and deleting debts in Supabase.
class DebtApiClient extends RemoteClient {
  /// Supabase table storing tracked debts.
  static const _debtsTable = 'debts';

  /// PostgREST select projection embedding nested settlement rows and origin transaction scope.
  static const _selectWithSettlements =
      '*, debt_settlements(*), origin_transaction:transactions!origin_transaction_id(ledger_id, wallet_id)';

  /// RPC creating a debt and optional originating cash-flow transaction atomically.
  static const _createDebtRpc = 'create_debt';

  /// RPC recording a settlement and optional principal/interest transactions atomically.
  static const _recordSettlementRpc = 'record_debt_settlement';

  /// RPC deleting a settlement and reversing its balance/transaction impact atomically.
  static const _deleteSettlementRpc = 'delete_debt_settlement';

  /// RPC deleting a debt and all linked transactions atomically.
  static const _deleteDebtRpc = 'delete_debt';

  /// Primary key column identifying a debt row.
  static const _idColumn = 'id';

  /// Issue-date column used for default descending ordering.
  static const _issuedAtColumn = 'issued_at';

  /// Editable title column.
  static const _titleColumn = 'title';

  /// Editable due-date column.
  static const _dueAtColumn = 'due_at';

  /// Editable note column.
  static const _noteColumn = 'note';

  /// Creates a debt API client backed by the shared Supabase [client].
  const DebtApiClient(super.client);

  /// Returns all debts accessible to the signed-in user with nested settlements.
  Future<List<DebtDto>> getAll() => run(() async {
    final rows = await client
        .from(_debtsTable)
        .select(_selectWithSettlements)
        .order(_issuedAtColumn, ascending: false)
        .order(_idColumn, ascending: false);
    return rows.map(DebtDto.fromJson).toList(growable: false);
  });

  /// Returns a single debt identified by [id] with nested settlements.
  Future<DebtDto> getById(String id) => run(() async {
    final row = await client.from(_debtsTable).select(_selectWithSettlements).eq(_idColumn, id).single();
    return DebtDto.fromJson(row);
  });

  /// Invokes `create_debt` RPC and returns the newly created debt UUID.
  Future<String> create({
    required String contactId,
    required DebtDirection direction,
    required String title,
    required String currencyCode,
    required int principalMinor,
    required DateTime issuedAt,
    DateTime? dueAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    double exchangeRate = 1.0,
    int? baseAmountMinor,
  }) => run(() async {
    final result = await client.rpc<dynamic>(
      _createDebtRpc,
      params: <String, dynamic>{
        'p_contact_id': contactId,
        'p_direction': encodeDebtDirection(direction),
        'p_title': title.trim(),
        'p_currency_code': currencyCode.trim().toUpperCase(),
        'p_principal_minor': principalMinor,
        'p_issued_at': issuedAt.toUtc().toIso8601String(),
        'p_due_at': dueAt?.toUtc().toIso8601String(),
        'p_note': _normalizeOptional(note),
        'p_record_transaction': recordTransaction,
        'p_ledger_id': recordTransaction ? ledgerId : null,
        'p_wallet_id': recordTransaction ? walletId : null,
        'p_exchange_rate': exchangeRate,
        'p_base_amount_minor': baseAmountMinor,
      },
    );
    return result as String;
  });

  /// Updates editable metadata ([title], [dueAt], [note]) for debt [id] and returns the updated DTO.
  Future<DebtDto> update({required String id, required String title, DateTime? dueAt, String? note}) => run(() async {
    final row = await client
        .from(_debtsTable)
        .update(<String, dynamic>{
          _titleColumn: title.trim(),
          _dueAtColumn: dueAt?.toUtc().toIso8601String(),
          _noteColumn: _normalizeOptional(note),
        })
        .eq(_idColumn, id)
        .select(_selectWithSettlements)
        .single();
    return DebtDto.fromJson(row);
  });

  /// Invokes `record_debt_settlement` RPC and returns the created settlement UUID.
  Future<String> recordSettlement({
    required String debtId,
    required int principalMinor,
    int interestMinor = 0,
    required DateTime settledAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    String? interestCategoryId,
    double exchangeRate = 1.0,
    int? basePrincipalMinor,
    int? baseInterestMinor,
  }) => run(() async {
    final result = await client.rpc<dynamic>(
      _recordSettlementRpc,
      params: <String, dynamic>{
        'p_debt_id': debtId,
        'p_principal_minor': principalMinor,
        'p_interest_minor': interestMinor,
        'p_settled_at': settledAt.toUtc().toIso8601String(),
        'p_note': _normalizeOptional(note),
        'p_record_transaction': recordTransaction,
        'p_ledger_id': recordTransaction ? ledgerId : null,
        'p_wallet_id': recordTransaction ? walletId : null,
        'p_interest_category_id': (recordTransaction && interestMinor > 0) ? interestCategoryId : null,
        'p_exchange_rate': exchangeRate,
        'p_base_principal_minor': basePrincipalMinor,
        'p_base_interest_minor': baseInterestMinor,
      },
    );
    return result as String;
  });

  /// Invokes `delete_debt_settlement` RPC for [settlementId].
  Future<void> deleteSettlement(String settlementId) => run(() async {
    await client.rpc<dynamic>(_deleteSettlementRpc, params: <String, dynamic>{'p_settlement_id': settlementId});
  });

  /// Invokes `delete_debt` RPC for [id].
  Future<void> delete(String id) => run(() async {
    await client.rpc<dynamic>(_deleteDebtRpc, params: <String, dynamic>{'p_debt_id': id});
  });
}

/// Trims an optional string and returns `null` when empty.
String? _normalizeOptional(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}
