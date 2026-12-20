part of 'category_api_client.dart';

/// Serialized category row returned by Supabase PostgREST.
@freezed
abstract class CategoryDto with _$CategoryDto {
  /// Creates a category DTO matching `public.categories` columns.
  const factory CategoryDto({
    /// Unique category UUID.
    required String id,

    /// Owning ledger UUID.
    @JsonKey(name: 'ledger_id') required String ledgerId,

    /// Human-readable category name.
    required String name,

    /// Backend category type code (`expense` or `income`).
    required String type,

    /// Display sort order.
    @JsonKey(name: 'sort_order') required int sortOrder,

    /// Whether this category was created by the system bootstrap.
    @JsonKey(name: 'is_system') required bool isSystem,

    /// Whether this category is archived.
    @JsonKey(name: 'is_archived') required bool isArchived,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Last update timestamp.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Optional parent category UUID.
    @JsonKey(name: 'parent_id') String? parentId,

    /// Optional UI icon token.
    String? icon,

    /// Optional hex display color.
    String? color,

    /// Embedded PostgREST aggregate list for related transactions.
    @Default(<TransactionCountDto>[]) List<TransactionCountDto> transactions,
  }) = _CategoryDto;

  /// Decodes a [CategoryDto] from a JSON map.
  factory CategoryDto.fromJson(Map<String, dynamic> json) => _$CategoryDtoFromJson(json);
}

/// Domain mapping helpers for [CategoryDto].
extension CategoryDtoX on CategoryDto {
  /// Converts this API response to its domain [Category] representation.
  Category toDomain() {
    final count = transactions.isEmpty ? 0 : transactions.first.count;
    return Category(
      id: id,
      ledgerId: ledgerId,
      parentId: parentId,
      name: name,
      type: _parseCategoryType(type),
      icon: icon,
      color: color,
      sortOrder: sortOrder,
      isSystem: isSystem,
      isArchived: isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt,
      transactionCount: count,
    );
  }
}

/// Converts a backend category type code to [CategoryType].
CategoryType _parseCategoryType(String raw) {
  return switch (raw) {
    'income' => CategoryType.income,
    'expense' => CategoryType.expense,
    _ => throw FormatException('Unknown category type: $raw'),
  };
}
