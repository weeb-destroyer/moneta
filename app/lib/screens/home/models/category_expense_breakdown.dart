import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';

/// Synthetic identifier assigned to expenses without a resolvable category.
const _uncategorizedKey = '__uncategorized__';

/// Percentage multiplier converting a fraction (`0..1`) into percent (`0..100`).
const _percentScale = 100.0;

/// Single parent-level slice displayed in the monthly expense donut chart.
class CategoryExpenseSlice {
  /// Creates a parent-category expense slice.
  const CategoryExpenseSlice({
    required this.categoryId,
    required this.categoryName,
    required this.amountMinor,
    required this.percentage,
    this.colorHex,
  });

  /// Identifier of the root/parent category, or a synthetic key when uncategorized.
  final String categoryId;

  /// Display name of the root/parent category.
  final String categoryName;

  /// Optional hex color configured on the root/parent category.
  final String? colorHex;

  /// Total expense amount in base-currency minor units rolled up to this parent category.
  final int amountMinor;

  /// Share of total monthly expenses in the range `0..100`.
  final double percentage;
}

/// Aggregated monthly expense totals rolled up to parent categories only.
class CategoryExpenseBreakdown {
  /// Creates an expense breakdown summary.
  const CategoryExpenseBreakdown({required this.totalMinor, required this.slices});

  /// Empty breakdown containing no expense slices.
  static const empty = CategoryExpenseBreakdown(totalMinor: 0, slices: <CategoryExpenseSlice>[]);

  /// Combined expense amount across all slices in base-currency minor units.
  final int totalMinor;

  /// Parent-category slices sorted descending by [CategoryExpenseSlice.amountMinor].
  final List<CategoryExpenseSlice> slices;

  /// Aggregates [transactions] into parent-level expense slices using [categories] hierarchy.
  ///
  /// Only `TransactionType.expense` entries with positive `baseAmountMinor` are included.
  /// Child and deeper subcategories roll up into their topmost resolvable parent category.
  factory CategoryExpenseBreakdown.fromTransactions({
    required List<Transaction> transactions,
    required List<Category> categories,
    required String uncategorizedLabel,
  }) {
    final categoryById = {for (final category in categories) category.id: category};
    final totalsByKey = <String, int>{};
    final rootByKey = <String, Category?>{};
    var totalMinor = 0;

    for (final tx in transactions) {
      if (tx.type != TransactionType.expense || tx.baseAmountMinor <= 0) continue;

      final root = _resolveRootCategory(tx.categoryId, categoryById);
      final key = root?.id ?? _uncategorizedKey;
      rootByKey[key] = root;
      totalsByKey[key] = (totalsByKey[key] ?? 0) + tx.baseAmountMinor;
      totalMinor += tx.baseAmountMinor;
    }

    if (totalMinor <= 0 || totalsByKey.isEmpty) {
      return empty;
    }

    final slices = [
      for (final entry in totalsByKey.entries)
        CategoryExpenseSlice(
          categoryId: entry.key,
          categoryName: rootByKey[entry.key]?.name ?? uncategorizedLabel,
          colorHex: rootByKey[entry.key]?.color,
          amountMinor: entry.value,
          percentage: (entry.value / totalMinor) * _percentScale,
        ),
    ]..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));

    return CategoryExpenseBreakdown(totalMinor: totalMinor, slices: List.unmodifiable(slices));
  }

  /// Walks `parentId` links upward to the topmost resolvable category, guarding against cycles.
  static Category? _resolveRootCategory(String? categoryId, Map<String, Category> categoryById) {
    if (categoryId == null || categoryId.isEmpty) return null;
    var current = categoryById[categoryId];
    if (current == null) return null;

    final visited = <String>{current.id};
    while (current!.parentId != null) {
      final parent = categoryById[current.parentId!];
      if (parent == null || !visited.add(parent.id)) break;
      current = parent;
    }
    return current;
  }
}
