import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginated_result_dto.freezed.dart';
part 'paginated_result_dto.g.dart';

/// A generic page decoded from an API response.
@Freezed(genericArgumentFactories: true)
abstract class PaginatedResultDto<T> with _$PaginatedResultDto<T> {
  /// Creates an API page containing [items] and the unpaged [totalCount].
  const factory PaginatedResultDto({
    /// The DTOs returned for the requested page, in API order.
    required List<T> items,

    /// The number of matching records available across all API pages.
    required int totalCount,
  }) = _PaginatedResultDto<T>;

  /// Decodes an API page using [fromJsonT] for each generic item.
  factory PaginatedResultDto.fromJson(Map<String, dynamic> json, T Function(Object?) fromJsonT) =>
      _$PaginatedResultDtoFromJson(json, fromJsonT);
}

/// Converts API pages into pages of domain entities.
extension PaginatedResultDtoX<T> on PaginatedResultDto<T> {
  /// Maps every item with [itemMapper] while preserving [PaginatedResult.totalCount].
  PaginatedResult<R> toDomain<R>(R Function(T item) itemMapper) {
    return PaginatedResult<R>(items: items.map(itemMapper).toList(growable: false), totalCount: totalCount);
  }
}
