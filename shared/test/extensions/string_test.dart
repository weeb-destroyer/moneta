import 'package:shared/shared.dart';
import 'package:test/test.dart';

void main() {
  group('capitalize', () {
    test('returns an empty string unchanged', () {
      expect(''.capitalize(), isEmpty);
    });

    test('converts the first character to uppercase', () {
      expect('bakery'.capitalize(), 'Bakery');
    });

    test('leaves the remaining characters unchanged', () {
      expect('bAKERY'.capitalize(), 'BAKERY');
    });

    test('leaves a string starting with an uppercase character unchanged', () {
      expect('Bakery'.capitalize(), 'Bakery');
    });
  });

  group('normalize', () {
    test('removes leading and trailing whitespace', () {
      expect('  bakery shop  '.normalize(), 'bakery shop');
    });

    test('replaces internal whitespace sequences with one space', () {
      expect('bakery\t  shop\nmenu'.normalize(), 'bakery shop menu');
    });

    test('converts uppercase characters to lowercase', () {
      expect('BAKERY Shop'.normalize(), 'bakery shop');
    });

    test('returns an empty string for whitespace-only input', () {
      expect(' \t\n '.normalize(), isEmpty);
    });

    test('leaves an already normalized string unchanged', () {
      expect('bakery shop'.normalize(), 'bakery shop');
    });
  });

  group('normalizeForSearch', () {
    test('strips Vietnamese diacritics and folds đ to d', () {
      expect('Cà phê sữa đá Đắk Lắk'.normalizeForSearch(), 'ca phe sua da dak lak');
    });

    test('collapses whitespace and lowercases text', () {
      expect('  Ăn   trưa\tVăn   Phòng  '.normalizeForSearch(), 'an trua van phong');
    });

    test('strips NFD combining diacritical marks', () {
      expect('Ca\u0300 phe\u0302'.normalizeForSearch(), 'ca phe');
    });

    test('returns empty string for blank input', () {
      expect('   \n\t  '.normalizeForSearch(), isEmpty);
    });
  });
}
