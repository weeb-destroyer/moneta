import 'package:app/screens/workspace_settings/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatMinorCurrency', () {
    test('formats zero-decimal VND amounts with dot separators and trailing symbol', () {
      expect(formatMinorCurrency(0, 'VND'), '0 ₫');
      expect(formatMinorCurrency(1500000, 'VND'), '1.500.000 ₫');
      expect(formatMinorCurrency(-500000, 'VND'), '-500.000 ₫');
    });

    test('formats two-decimal USD and EUR amounts from minor units', () {
      expect(formatMinorCurrency(0, 'USD'), r'$0.00');
      expect(formatMinorCurrency(2485000, 'USD'), r'$24,850.00');
      expect(formatMinorCurrency(-1250, 'EUR'), '-€12.50');
    });

    test('falls back to trailing ISO code for other currencies', () {
      expect(formatMinorCurrency(12345, 'CAD'), '123.45 CAD');
    });
  });

  group('parseSignedAmountToMinor', () {
    test('parses zero, positive, and negative zero-decimal currencies', () {
      expect(parseSignedAmountToMinor('0', 'VND'), 0);
      expect(parseSignedAmountToMinor('1.500.000', 'VND'), 1500000);
      expect(parseSignedAmountToMinor('-500.000', 'VND'), -500000);
      expect(parseSignedAmountToMinor('abc', 'VND'), isNull);
    });

    test('parses zero, positive, and negative two-decimal currencies', () {
      expect(parseSignedAmountToMinor('0', 'USD'), 0);
      expect(parseSignedAmountToMinor('250.5', 'USD'), 25050);
      expect(parseSignedAmountToMinor('-12.34', 'EUR'), -1234);
      expect(parseSignedAmountToMinor('-', 'USD'), isNull);
    });
  });

  group('formatMinorAmountForInput', () {
    test('formats zero-decimal and two-decimal amounts as editable numeric strings', () {
      expect(formatMinorAmountForInput(0, 'VND'), '0');
      expect(formatMinorAmountForInput(-500000, 'VND'), '-500000');
      expect(formatMinorAmountForInput(0, 'USD'), '0.00');
      expect(formatMinorAmountForInput(25050, 'USD'), '250.50');
      expect(formatMinorAmountForInput(-1234, 'EUR'), '-12.34');
    });
  });
}
