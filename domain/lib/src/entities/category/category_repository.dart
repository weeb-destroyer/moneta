part of 'category.dart';

/// Contract for reading categories belonging to a ledger.
abstract class CategoryRepository extends BaseRepository<CategoryFailure> {
  /// Returns active categories for [ledgerId] ordered by display priority.
  TaskEither<CategoryFailure, List<Category>> getByLedgerId(String ledgerId);
}
