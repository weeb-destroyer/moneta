import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('defaults to the first page with twenty items', () {
    const input = PaginationInput();

    expect(input.pageNumber, 0);
    expect(input.pageSize, 20);
    expect(input.skipCount, 0);
    expect(input.filter, isNull);
  });

  test('rejects invalid page coordinates', () {
    expect(() => PaginationInput(pageNumber: -1), throwsA(isA<AssertionError>()));
    expect(() => PaginationInput(pageSize: 0), throwsA(isA<AssertionError>()));
    expect(() => PaginationInput(pageSize: -1), throwsA(isA<AssertionError>()));
  });

  test('calculates skipped items and preserves the filter', () {
    const input = PaginationInput(pageNumber: 3, pageSize: 25, filter: 'active');

    expect(input.skipCount, 75);
    expect(input.filter, 'active');
  });
}
