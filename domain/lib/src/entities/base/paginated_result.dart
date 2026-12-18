import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginated_result.freezed.dart';

/// A page of domain entities and the total number available across all pages.
@freezed
abstract class PaginatedResult<T> with _$PaginatedResult<T> {
  /// Creates a page containing [items] and the unpaged [totalCount].
  const factory PaginatedResult({
    /// The entities returned for the requested page, in repository order.
    required List<T> items,

    /// The number of matching entities available across all pages.
    required int totalCount,
  }) = _PaginatedResult<T>;
}
