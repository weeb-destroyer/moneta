import 'package:app/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AmountInputFormatter', () {
    test('strips non-digits and groups VND thousands with dots', () {
      const formatter = AmountInputFormatter(currencyCode: 'VND');

      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '1500000abc', selection: TextSelection.collapsed(offset: 10)),
      );

      expect(result.text, '1.500.000');
      expect(result.selection.extentOffset, '1.500.000'.length);
    });

    test('preserves cursor position when inserting separator mid-number', () {
      const formatter = AmountInputFormatter(currencyCode: 'VND');

      final result = formatter.formatEditUpdate(
        const TextEditingValue(text: '150', selection: TextSelection.collapsed(offset: 1)),
        const TextEditingValue(text: '1250', selection: TextSelection.collapsed(offset: 2)),
      );

      expect(result.text, '1.250');
      expect(result.selection.extentOffset, 3);
    });

    test('groups decimal currencies with commas and caps fractional digits', () {
      const formatter = AmountInputFormatter(currencyCode: 'USD');

      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '12345.6789', selection: TextSelection.collapsed(offset: 10)),
      );

      expect(result.text, '12,345.67');
    });

    test('supports optional leading minus only when allowNegative is true', () {
      const positiveOnly = AmountInputFormatter(currencyCode: 'VND', allowNegative: false);
      const allowNegative = AmountInputFormatter(currencyCode: 'VND', allowNegative: true);

      expect(positiveOnly.formatText('-500000'), '500.000');
      expect(allowNegative.formatText('-500000'), '-500.000');
      expect(allowNegative.formatText('50-000'), '50.000');
    });

    test('clamps selection and clears composing when clearing or rejecting non-digits', () {
      const formatter = AmountInputFormatter(currencyCode: 'VND');

      final cleared = formatter.formatEditUpdate(
        const TextEditingValue(text: '50.000', selection: TextSelection.collapsed(offset: 6)),
        const TextEditingValue(
          text: '',
          selection: TextSelection.collapsed(offset: 6),
          composing: TextRange(start: 6, end: 6),
        ),
      );
      expect(cleared.text, '');
      expect(cleared.selection, const TextSelection.collapsed(offset: 0));
      expect(cleared.composing, TextRange.empty);

      final rejected = formatter.formatEditUpdate(
        const TextEditingValue(text: '50.000', selection: TextSelection.collapsed(offset: 6)),
        const TextEditingValue(
          text: 'abcdef',
          selection: TextSelection.collapsed(offset: 6),
          composing: TextRange(start: 0, end: 6),
        ),
      );
      expect(rejected.text, '');
      expect(rejected.selection, const TextSelection.collapsed(offset: 0));
      expect(rejected.composing, TextRange.empty);
    });
  });

  group('AppAmountField', () {
    testWidgets('formats prefilled text and restricts live typing to numbers with separators', (tester) async {
      final controller = TextEditingController(text: '150000');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppAmountField(controller: controller, currencyCode: 'VND', labelText: 'Amount'),
          ),
        ),
      );

      expect(controller.text, '150.000');

      await tester.enterText(find.byType(AppAmountField), '2500000xyz');
      await tester.pump();

      expect(controller.text, '2.500.000');
    });
  });
}
