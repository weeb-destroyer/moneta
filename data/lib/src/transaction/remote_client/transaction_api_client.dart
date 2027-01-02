import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

import '../../base/base.dart';

part 'transaction_api_client.freezed.dart';
part 'transaction_api_client.g.dart';
part 'transaction_dto.dart';

/// Remote client for reading, creating, updating, and deleting ledger transactions in Supabase.
class TransactionApiClient extends RemoteClient {
  /// Supabase table storing ledger transactions.
  static const _transactionsTable = 'transactions';

  /// PostgREST select projection embedding tagged contact IDs, optional linked reminder summary,
  /// and optional linked debt counterparty metadata (from debt origination or settlements).
  static const _transactionSelect =
      '*, transaction_contacts(contact_id), reminders(title, remind_at, status), '
      'origin_debts:debts!origin_transaction_id(contact_id, contact:contacts(name)), '
      'settlement_debts:debt_settlements!transaction_id(debt:debts(contact_id, contact:contacts(name))), '
      'settlement_interest_debts:debt_settlements!interest_transaction_id(debt:debts(contact_id, contact:contacts(name)))';

  /// Column filtering transactions by owning ledger.
  static const _ledgerIdColumn = 'ledger_id';

  /// Cash-basis timestamp column used for chronological ordering and range filtering.
  static const _transactedAtColumn = 'transacted_at';

  /// Accrual-basis timestamp column used for chronological ordering and range filtering.
  static const _incurredAtColumn = 'incurred_at';

  /// Generated normalized search column combining `description` and `note`.
  static const _searchTextColumn = 'search_text';

  /// Source wallet foreign-key column.
  static const _walletIdColumn = 'wallet_id';

  /// Destination wallet foreign-key column for transfer transactions.
  static const _destinationWalletIdColumn = 'destination_wallet_id';

  /// Category foreign-key column for expense and income transactions.
  static const _categoryIdColumn = 'category_id';

  /// Primary key column used as a deterministic tie-breaker when timestamps match.
  static const _idColumn = 'id';

  /// RPC returning split-bill participants for an anchor expense transaction.
  static const _getSplitParticipantsRpc = 'get_split_expense_participants';

  /// RPC atomically creating a split-bill expense anchor and linked `lend` + debt rows.
  static const _createSplitExpenseRpc = 'create_split_expense';

  /// RPC atomically updating an expense and its linked split-bill `lend` + debt rows.
  static const _updateSplitExpenseRpc = 'update_split_expense';

  /// RPC atomically deleting a split-bill expense anchor and all linked `lend` + debt rows.
  static const _deleteSplitExpenseRpc = 'delete_split_expense';

  /// RPC atomically replacing the tagged contact list for a transaction.
  static const _setTransactionContactsRpc = 'set_transaction_contacts';

  /// RPC atomically upserting or clearing the linked event reminder for an expense transaction.
  static const _setTransactionReminderRpc = 'set_transaction_reminder';

  /// RPC atomically bulk-importing expense and income transactions with optional tagged contacts.
  static const _importTransactionsRpc = 'import_transactions';

  /// Maximum number of rows sent per `import_transactions` RPC call.
  static const _importBatchSize = 300;

  /// Number of transaction rows fetched per PostgREST page to avoid the default 1000-row cap.
  static const _queryPageSize = 1000;

  /// Creates a transaction API client backed by the shared Supabase [client].
  const TransactionApiClient(super.client);

  /// Maps [dateBasis] to its corresponding Supabase timestamp column name.
  String _columnForDateBasis(TransactionDateBasis dateBasis) => switch (dateBasis) {
    TransactionDateBasis.transactedAt => _transactedAtColumn,
    TransactionDateBasis.incurredAt => _incurredAtColumn,
  };

  /// Normalizes [searchQuery] and wraps it in an escaped PostgreSQL `LIKE` contains pattern, or `null` when empty.
  String? _buildSearchLikePattern(String? searchQuery) {
    if (searchQuery == null) return null;
    final normalized = searchQuery.normalizeForSearch();
    if (normalized.isEmpty) return null;
    final escaped = normalized.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
    return '%$escaped%';
  }

  /// Returns transactions across all accessible ledgers whose [dateBasis] timestamp lies in `[startAt, endAt)`.
  ///
  /// Optional filters narrow results by normalized [searchQuery] (`description` + `note`),
  /// [walletId] (matching either `wallet_id` or `destination_wallet_id`), and [categoryIds].
  Future<List<TransactionDto>> getAll({
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
    String? searchQuery,
    String? walletId,
    List<String>? categoryIds,
  }) => run(() async {
    final dateColumn = _columnForDateBasis(dateBasis);
    final startIso = startAt.toUtc().toIso8601String();
    final endIso = endAt.toUtc().toIso8601String();
    final likePattern = _buildSearchLikePattern(searchQuery);
    final trimmedWalletId = walletId?.trim();
    final normalizedCategoryIds = categoryIds
        ?.map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toList(growable: false);

    final allRows = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      var query = client
          .from(_transactionsTable)
          .select(_transactionSelect)
          .gte(dateColumn, startIso)
          .lt(dateColumn, endIso);
      if (likePattern != null) {
        query = query.like(_searchTextColumn, likePattern);
      }
      if (trimmedWalletId != null && trimmedWalletId.isNotEmpty) {
        query = query.or('$_walletIdColumn.eq.$trimmedWalletId,$_destinationWalletIdColumn.eq.$trimmedWalletId');
      }
      if (normalizedCategoryIds != null && normalizedCategoryIds.isNotEmpty) {
        if (normalizedCategoryIds.length == 1) {
          query = query.eq(_categoryIdColumn, normalizedCategoryIds.first);
        } else {
          query = query.inFilter(_categoryIdColumn, normalizedCategoryIds);
        }
      }
      final page = await query
          .order(dateColumn, ascending: false)
          .order(_idColumn, ascending: false)
          .range(offset, offset + _queryPageSize - 1);
      allRows.addAll(page);
      if (page.length < _queryPageSize) break;
      offset += _queryPageSize;
    }
    return allRows.map(TransactionDto.fromJson).toList(growable: false);
  });

  /// Returns transactions for [ledgerId] whose [dateBasis] timestamp lies in `[startAt, endAt)`.
  ///
  /// Optional filters narrow results by normalized [searchQuery] (`description` + `note`),
  /// [walletId] (matching either `wallet_id` or `destination_wallet_id`), and [categoryIds].
  Future<List<TransactionDto>> getByLedgerId({
    required String ledgerId,
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
    String? searchQuery,
    String? walletId,
    List<String>? categoryIds,
  }) => run(() async {
    final dateColumn = _columnForDateBasis(dateBasis);
    var query = client
        .from(_transactionsTable)
        .select(_transactionSelect)
        .eq(_ledgerIdColumn, ledgerId)
        .gte(dateColumn, startAt.toUtc().toIso8601String())
        .lt(dateColumn, endAt.toUtc().toIso8601String());
    final likePattern = _buildSearchLikePattern(searchQuery);
    if (likePattern != null) {
      query = query.like(_searchTextColumn, likePattern);
    }
    final trimmedWalletId = walletId?.trim();
    if (trimmedWalletId != null && trimmedWalletId.isNotEmpty) {
      query = query.or('$_walletIdColumn.eq.$trimmedWalletId,$_destinationWalletIdColumn.eq.$trimmedWalletId');
    }
    final normalizedCategoryIds = categoryIds
        ?.map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
    if (normalizedCategoryIds != null && normalizedCategoryIds.isNotEmpty) {
      if (normalizedCategoryIds.length == 1) {
        query = query.eq(_categoryIdColumn, normalizedCategoryIds.first);
      } else {
        query = query.inFilter(_categoryIdColumn, normalizedCategoryIds);
      }
    }
    final rows = await query.order(dateColumn, ascending: false).order(_idColumn, ascending: false);
    return rows.map(TransactionDto.fromJson).toList(growable: false);
  });

  /// Inserts a new transaction row from [request] and returns the created DTO.
  Future<TransactionDto> create(TransactionCreateRequestDto request) => run(() async {
    final row = await client.from(_transactionsTable).insert(request.toJson()).select(_transactionSelect).single();
    return TransactionDto.fromJson(row);
  });

  /// Updates an existing transaction row identified by [id] from [request] and returns the updated DTO.
  Future<TransactionDto> update({required String id, required TransactionUpdateRequestDto request}) => run(() async {
    final row = await client
        .from(_transactionsTable)
        .update(request.toJson())
        .eq(_idColumn, id)
        .select(_transactionSelect)
        .single();
    return TransactionDto.fromJson(row);
  });

  /// Permanently deletes the transaction row identified by [id].
  Future<void> delete(String id) => run(() async {
    await client.from(_transactionsTable).delete().eq(_idColumn, id);
  });

  /// Returns split-bill participant DTOs linked to the anchor expense identified by [transactionId].
  Future<List<SplitExpenseParticipantDto>> getSplitParticipants(String transactionId) => run(() async {
    final rows = await client.rpc<List<dynamic>>(
      _getSplitParticipantsRpc,
      params: <String, dynamic>{'p_transaction_id': transactionId},
    );
    return rows
        .map((row) => SplitExpenseParticipantDto.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList(growable: false);
  });

  /// Calls `create_split_expense` and returns the created anchor expense [TransactionDto].
  Future<TransactionDto> createSplitExpense({
    required String ledgerId,
    required String walletId,
    required String categoryId,
    required DateTime transactedAt,
    required DateTime incurredAt,
    required int myAmountMinor,
    required String currencyCode,
    required double exchangeRate,
    required int baseMyAmountMinor,
    required String title,
    required List<Map<String, dynamic>> splits,
    String? description,
    String? note,
  }) => run(() async {
    final transactionId = await client.rpc<String>(
      _createSplitExpenseRpc,
      params: <String, dynamic>{
        'p_ledger_id': ledgerId,
        'p_wallet_id': walletId,
        'p_category_id': categoryId,
        'p_transacted_at': transactedAt.toUtc().toIso8601String(),
        'p_incurred_at': incurredAt.toUtc().toIso8601String(),
        'p_my_amount_minor': myAmountMinor,
        'p_currency_code': currencyCode,
        'p_exchange_rate': exchangeRate,
        'p_base_my_amount_minor': baseMyAmountMinor,
        'p_title': title,
        'p_description': description,
        'p_note': note,
        'p_splits': splits,
      },
    );
    final row = await client.from(_transactionsTable).select(_transactionSelect).eq(_idColumn, transactionId).single();
    return TransactionDto.fromJson(row);
  });

  /// Calls `update_split_expense` and returns the updated anchor expense [TransactionDto].
  Future<TransactionDto> updateSplitExpense({
    required String id,
    required String walletId,
    required String categoryId,
    required DateTime transactedAt,
    required DateTime incurredAt,
    required int myAmountMinor,
    required String currencyCode,
    required double exchangeRate,
    required int baseMyAmountMinor,
    required List<Map<String, dynamic>> splits,
    String? title,
    String? description,
    String? note,
  }) => run(() async {
    final transactionId = await client.rpc<String>(
      _updateSplitExpenseRpc,
      params: <String, dynamic>{
        'p_transaction_id': id,
        'p_wallet_id': walletId,
        'p_category_id': categoryId,
        'p_transacted_at': transactedAt.toUtc().toIso8601String(),
        'p_incurred_at': incurredAt.toUtc().toIso8601String(),
        'p_my_amount_minor': myAmountMinor,
        'p_currency_code': currencyCode,
        'p_exchange_rate': exchangeRate,
        'p_base_my_amount_minor': baseMyAmountMinor,
        'p_title': title,
        'p_description': description,
        'p_note': note,
        'p_splits': splits,
      },
    );
    final row = await client.from(_transactionsTable).select(_transactionSelect).eq(_idColumn, transactionId).single();
    return TransactionDto.fromJson(row);
  });

  /// Calls `delete_split_expense` to atomically remove a split-bill expense and all linked debt entries.
  Future<void> deleteSplitExpense(String transactionId) => run(() async {
    await client.rpc<void>(_deleteSplitExpenseRpc, params: <String, dynamic>{'p_transaction_id': transactionId});
  });

  /// Calls `set_transaction_contacts` to replace the tagged contact IDs for [transactionId].
  Future<void> setTransactionContacts({required String transactionId, required List<String> contactIds}) =>
      run(() async {
        await client.rpc<void>(
          _setTransactionContactsRpc,
          params: <String, dynamic>{'p_transaction_id': transactionId, 'p_contact_ids': contactIds},
        );
      });

  /// Calls `set_transaction_reminder` to upsert or clear the event reminder linked to [transactionId].
  Future<void> setTransactionReminder({
    required String transactionId,
    DateTime? remindAt,
    String? title,
    String? note,
  }) => run(() async {
    await client.rpc<void>(
      _setTransactionReminderRpc,
      params: <String, dynamic>{
        'p_transaction_id': transactionId,
        'p_title': title?.trim(),
        'p_remind_at': remindAt?.toUtc().toIso8601String(),
        'p_note': note?.trim(),
      },
    );
  });

  /// Calls `import_transactions` in chunks of [_importBatchSize] and returns the total inserted row count.
  Future<int> importTransactions(List<Map<String, dynamic>> rows) => run(() async {
    if (rows.isEmpty) return 0;
    var totalInserted = 0;
    for (var start = 0; start < rows.length; start += _importBatchSize) {
      final end = (start + _importBatchSize).clamp(0, rows.length);
      final batch = rows.sublist(start, end);
      final inserted = await client.rpc<int>(_importTransactionsRpc, params: <String, dynamic>{'p_rows': batch});
      totalInserted += inserted;
    }
    return totalInserted;
  });
}
