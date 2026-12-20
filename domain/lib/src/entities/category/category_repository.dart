part of 'category.dart';

/// Contract for reading, creating, updating, and deleting categories belonging to a ledger.
abstract class CategoryRepository extends BaseRepository<CategoryFailure> {
  /// Returns active categories across all user ledgers ordered by display priority.
  TaskEither<CategoryFailure, List<Category>> getAll();

  /// Returns active categories for [ledgerId] ordered by display priority.
  TaskEither<CategoryFailure, List<Category>> getByLedgerId(String ledgerId);

  /// Creates a new category (or subcategory when [parentId] is provided) in [ledgerId].
  TaskEither<CategoryFailure, Category> create({
    required String ledgerId,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
    int? sortOrder,
  });

  /// Updates an existing category identified by [id].
  TaskEither<CategoryFailure, Category> update({
    required String id,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
  });

  /// Permanently deletes an unused category identified by [id].
  TaskEither<CategoryFailure, Unit> delete(String id);
}
