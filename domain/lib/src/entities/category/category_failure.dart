part of 'category.dart';

/// Base failure type for category operations.
abstract class CategoryFailure extends BaseFailure {
  /// Creates a category failure with a stable [code] and category [type].
  const CategoryFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected category operation failure.
final class CategoryDefaultFailure extends CategoryFailure {
  /// Creates a default category failure.
  const CategoryDefaultFailure({super.type, super.debugMessage}) : super('CATEGORY_DEFAULT_FAILURE');
}

/// Failure emitted when attempting to change the type of a category that has subcategories or transactions.
final class CategoryTypeLockedFailure extends CategoryFailure {
  /// Stable failure code reported when category type updates are rejected.
  static const failureCode = 'CATEGORY_TYPE_LOCKED';

  /// Creates a type-locked category failure.
  const CategoryTypeLockedFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when deleting a category that has subcategories or assigning a parent to one with children.
final class CategoryHasChildrenFailure extends CategoryFailure {
  /// Stable failure code reported when a category has direct subcategories blocking the operation.
  static const failureCode = 'CATEGORY_HAS_CHILDREN';

  /// Creates a has-children category failure.
  const CategoryHasChildrenFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when attempting to delete a category that already has transactions.
final class CategoryInUseFailure extends CategoryFailure {
  /// Stable failure code reported when deleting a category referenced by transactions.
  static const failureCode = 'CATEGORY_IN_USE';

  /// Creates an in-use category failure.
  const CategoryInUseFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when the selected parent category violates hierarchy, ledger, or type rules.
final class CategoryInvalidParentFailure extends CategoryFailure {
  /// Stable failure code reported when a parent category reference is invalid.
  static const failureCode = 'CATEGORY_INVALID_PARENT';

  /// Creates an invalid-parent category failure.
  const CategoryInvalidParentFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when attempting to delete a protected system category (such as "Khác").
final class CategorySystemProtectedFailure extends CategoryFailure {
  /// Stable failure code reported when deleting a protected system category is rejected.
  static const failureCode = 'CATEGORY_SYSTEM_PROTECTED';

  /// Creates a system-protected category failure.
  const CategorySystemProtectedFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}
