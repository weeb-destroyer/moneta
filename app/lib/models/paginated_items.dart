import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginated_items.freezed.dart';

/// Items and page coordinates retained for a paginated selection.
@freezed
abstract class PaginatedItems<T> with _$PaginatedItems<T> {
  /// Creates an empty or partially loaded paginated collection.
  const factory PaginatedItems({
    /// Items loaded so far in server order.
    @Default([]) List<T> items,

    /// Total matching item count reported by the server.
    @Default(0) int totalCount,

    /// Zero-based page number used by the next append request.
    @Default(0) int nextPage,
  }) = _PaginatedItems;

  const PaginatedItems._();

  /// Whether the server reports more items than have been loaded.
  bool get hasMore => items.length < totalCount;
}
