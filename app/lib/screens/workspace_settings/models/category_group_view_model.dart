import 'package:domain/domain.dart';

/// Presentation model pairing a root [Category] with its direct subcategories.
class CategoryGroupViewModel {
  /// Creates a grouped category view model.
  const CategoryGroupViewModel({required this.category, required this.subcategories});

  /// Root category whose `parentId` is `null`.
  final Category category;

  /// Direct child categories ordered by display priority.
  final List<Category> subcategories;

  /// Combined transaction count across the root category and all of its subcategories.
  int get totalTransactionCount =>
      category.transactionCount + subcategories.fold(0, (total, child) => total + child.transactionCount);
}
