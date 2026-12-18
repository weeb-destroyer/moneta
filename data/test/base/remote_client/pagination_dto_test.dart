import 'package:data/src/base/remote_client/paginated_result_dto.dart';
import 'package:test/test.dart';

void main() {
  group('PaginatedResultDto', () {
    test('decodes and encodes generic page data', () {
      final result = PaginatedResultDto<int>.fromJson({
        'items': [1, 2],
        'totalCount': 5,
      }, (json) => (json! as num).toInt());

      expect(result.items, [1, 2]);
      expect(result.totalCount, 5);
      expect(result.toJson((item) => item), {
        'items': [1, 2],
        'totalCount': 5,
      });
    });

    test('maps every item to a domain page and preserves the total count', () {
      const result = PaginatedResultDto<int>(items: [1, 2], totalCount: 5);

      final domainResult = result.toDomain((item) => 'item-$item');

      expect(domainResult.items, ['item-1', 'item-2']);
      expect(domainResult.totalCount, 5);
    });

    test('maps an empty API page', () {
      const result = PaginatedResultDto<int>(items: [], totalCount: 0);

      final domainResult = result.toDomain((item) => item.toString());

      expect(domainResult.items, isEmpty);
      expect(domainResult.totalCount, 0);
    });
  });
}
