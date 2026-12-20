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
}
