import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('preserves page items and the unpaged total count', () {
    final result = const PaginatedResult<int>(items: [1, 2], totalCount: 5);

    expect(result.items, [1, 2]);
    expect(result.totalCount, 5);
    expect(result, const PaginatedResult<int>(items: [1, 2], totalCount: 5));
    expect(result.copyWith(totalCount: 6), const PaginatedResult<int>(items: [1, 2], totalCount: 6));
  });
}
