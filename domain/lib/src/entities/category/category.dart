import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'category.freezed.dart';
part 'category_failure.dart';
part 'category_repository.dart';

/// An expense or income category (or subcategory) belonging to a ledger.
@freezed
abstract class Category with _$Category {
  /// Creates a category entity.
  const factory Category({
    /// Unique category identifier (UUID).
    required String id,

    /// Owning ledger identifier (UUID).
    required String ledgerId,

    /// Human-readable category name.
    required String name,

    /// Transaction direction supported by this category.
    required CategoryType type,

    /// Display ordering within its ledger and type.
    required int sortOrder,

    /// Whether this category is a protected system fallback category (such as "Khác") that cannot be deleted.
    required bool isSystem,

    /// Whether this category is archived and hidden from new entries.
    required bool isArchived,

    /// Timestamp when the category was created.
    required DateTime createdAt,

    /// Timestamp when the category was last updated.
    required DateTime updatedAt,

    /// Optional parent category identifier when this record is a subcategory.
    String? parentId,

    /// Optional UI icon token.
    String? icon,

    /// Optional hex display color.
    String? color,

    /// Total number of transactions categorized directly under this category.
    @Default(0) int transactionCount,
  }) = _Category;
}
