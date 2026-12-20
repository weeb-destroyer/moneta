import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';
import '../../ledger/remote_client/ledger_api_client.dart';

part 'category_api_client.freezed.dart';
part 'category_api_client.g.dart';
part 'category_dto.dart';

/// Remote client for reading ledger categories from Supabase.
class CategoryApiClient extends RemoteClient {
  /// Supabase table storing ledger categories.
  static const _categoriesTable = 'categories';

  /// PostgREST select projection including embedded transaction count.
  static const _selectWithTransactionCount = '*, transactions(count)';

  /// Column filtering categories by owning ledger.
  static const _ledgerIdColumn = 'ledger_id';

  /// Column filtering archived categories.
  static const _isArchivedColumn = 'is_archived';

  /// Primary display-order column.
  static const _sortOrderColumn = 'sort_order';

  /// Secondary tie-breaker column.
  static const _createdAtColumn = 'created_at';

  /// Creates a category API client backed by the shared Supabase [client].
  const CategoryApiClient(super.client);

  /// Returns active categories for [ledgerId] with embedded transaction counts.
  Future<List<CategoryDto>> getByLedgerId(String ledgerId) => run(() async {
    final rows = await client
        .from(_categoriesTable)
        .select(_selectWithTransactionCount)
        .eq(_ledgerIdColumn, ledgerId)
        .eq(_isArchivedColumn, false)
        .order(_sortOrderColumn, ascending: true)
        .order(_createdAtColumn, ascending: true);
    return rows.map(CategoryDto.fromJson).toList(growable: false);
  });
}
