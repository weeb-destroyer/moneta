import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';
import '../../ledger/remote_client/ledger_api_client.dart';

part 'category_api_client.freezed.dart';
part 'category_api_client.g.dart';
part 'category_dto.dart';

/// Remote client for reading, creating, updating, and deleting ledger categories in Supabase.
class CategoryApiClient extends RemoteClient {
  /// Supabase table storing ledger categories.
  static const _categoriesTable = 'categories';

  /// PostgREST select projection including embedded transaction count.
  static const _selectWithTransactionCount = '*, transactions(count)';

  /// Column identifying a category row.
  static const _idColumn = 'id';

  /// Column filtering categories by owning ledger.
  static const _ledgerIdColumn = 'ledger_id';

  /// Column storing the optional parent category identifier.
  static const _parentIdColumn = 'parent_id';

  /// Column storing the category display name.
  static const _nameColumn = 'name';

  /// Column storing the category transaction direction (`expense` or `income`).
  static const _typeColumn = 'type';

  /// Column storing the optional hex display color.
  static const _colorColumn = 'color';

  /// Column filtering archived categories.
  static const _isArchivedColumn = 'is_archived';

  /// Primary display-order column.
  static const _sortOrderColumn = 'sort_order';

  /// Secondary tie-breaker column.
  static const _createdAtColumn = 'created_at';

  /// Creates a category API client backed by the shared Supabase [client].
  const CategoryApiClient(super.client);

  /// Returns active categories across all accessible ledgers with embedded transaction counts.
  Future<List<CategoryDto>> getAll() => run(() async {
    final rows = await client
        .from(_categoriesTable)
        .select(_selectWithTransactionCount)
        .eq(_isArchivedColumn, false)
        .order(_sortOrderColumn, ascending: true)
        .order(_createdAtColumn, ascending: true);
    return rows.map(CategoryDto.fromJson).toList(growable: false);
  });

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

  /// Creates a new category row in [ledgerId] and returns the created DTO.
  Future<CategoryDto> create({
    required String ledgerId,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
    int? sortOrder,
  }) => run(() async {
    final payload = <String, dynamic>{
      _ledgerIdColumn: ledgerId,
      _nameColumn: name.trim(),
      _typeColumn: _encodeCategoryType(type),
      _parentIdColumn: parentId,
      _colorColumn: _normalizeColor(color),
      _sortOrderColumn: ?sortOrder,
    };
    final row = await client.from(_categoriesTable).insert(payload).select(_selectWithTransactionCount).single();
    return CategoryDto.fromJson(row);
  });

  /// Updates an existing category row identified by [id] and returns the updated DTO.
  Future<CategoryDto> update({
    required String id,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
  }) => run(() async {
    final row = await client
        .from(_categoriesTable)
        .update(<String, dynamic>{
          _nameColumn: name.trim(),
          _typeColumn: _encodeCategoryType(type),
          _parentIdColumn: parentId,
          _colorColumn: _normalizeColor(color),
        })
        .eq(_idColumn, id)
        .select(_selectWithTransactionCount)
        .single();
    return CategoryDto.fromJson(row);
  });

  /// Permanently deletes the category row identified by [id].
  Future<void> delete(String id) => run(() async {
    await client.from(_categoriesTable).delete().eq(_idColumn, id);
  });
}

/// Converts a [CategoryType] enum value to its backend code string.
String _encodeCategoryType(CategoryType type) {
  return switch (type) {
    CategoryType.expense => 'expense',
    CategoryType.income => 'income',
  };
}

/// Trims and uppercases an optional hex color string, returning `null` when empty.
String? _normalizeColor(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed.toUpperCase();
}
