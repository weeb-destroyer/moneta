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
