import 'package:app/screens/ledger/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('suggestAmountsMinor', () {
    test('returns empty list when currencyCode is empty', () {
      expect(suggestAmountsMinor(rawInput: '', currencyCode: ''), isEmpty);
      expect(suggestAmountsMinor(rawInput: '50', currencyCode: ''), isEmpty);
    });

    test('returns preset amounts when VND input is empty', () {
      expect(
        suggestAmountsMinor(rawInput: '   ', currencyCode: 'VND'),
        equals(const [20000, 50000, 100000, 200000, 500000]),
      );
    });

    test('returns scaled magnitude suggestions for small VND input', () {
      expect(
        suggestAmountsMinor(rawInput: '50', currencyCode: 'VND'),
        equals(const [50000, 500000, 5000000, 50000000]),
      );
    });

    test('stops suggesting when VND input is already large', () {
      expect(suggestAmountsMinor(rawInput: '1000000', currencyCode: 'VND'), isEmpty);
    });

    test('caps generated suggestions at maximum allowed amount', () {
      expect(
        suggestAmountsMinor(rawInput: '50000', currencyCode: 'VND'),
        equals(const [50000000, 500000000, 5000000000]),
      );
    });

    test('returns preset amounts when USD input is empty and none while typing', () {
      expect(
        suggestAmountsMinor(rawInput: '', currencyCode: 'USD'),
        equals(const [1000, 2000, 5000, 10000]),
      );
      expect(suggestAmountsMinor(rawInput: '25', currencyCode: 'USD'), isEmpty);
    });

    test('returns empty list for invalid non-empty zero-decimal input', () {
      expect(suggestAmountsMinor(rawInput: 'abc', currencyCode: 'VND'), isEmpty);
      expect(suggestAmountsMinor(rawInput: '0', currencyCode: 'VND'), isEmpty);
    });
  });
}
