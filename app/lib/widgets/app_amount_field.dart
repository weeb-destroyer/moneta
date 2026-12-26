import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/extensions.dart';
import '../models/models.dart';

/// Default currency code used when no currency is selected yet.
const _defaultCurrencyCode = 'VND';

/// Grouping interval for thousand separators.
const _thousandGroupSize = 3;

/// Formats numeric monetary input live with thousand separators while restricting input to valid numeric characters.
///
/// Zero-decimal currencies (such as `VND`, `JPY`, `KRW`) allow digits only (plus optional leading `-` when
/// [allowNegative] is `true`) and group thousands with `.` (e.g. `1.500.000`). Decimal currencies (such as `USD`,
/// `EUR`) allow digits and one `.` decimal point (up to the currency's decimal places) and group thousands with `,`
/// (e.g. `1,500.50`).
class AmountInputFormatter extends TextInputFormatter {
  /// Creates an amount input formatter for [currencyCode].
  const AmountInputFormatter({required this.currencyCode, this.allowNegative = false});

  /// Three-letter ISO 4217 currency code determining decimal precision and thousand separator style.
  final String currencyCode;

  /// Whether a leading minus sign (`-`) is permitted.
  final bool allowNegative;

  /// Formats [rawText] without altering any selection state.
  String formatText(String rawText) {
    return formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: rawText,
        selection: TextSelection.collapsed(offset: rawText.length),
      ),
    ).text;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final decimals = currencyDecimalDigits(currencyCode);
    final groupSeparator = decimals == 0 ? '.' : ',';
    final raw = newValue.text;
    final rawCursor = newValue.selection.isValid ? newValue.selection.extentOffset.clamp(0, raw.length) : raw.length;

    var isNegative = false;
    var hasDecimalPoint = false;
    final integerBuffer = StringBuffer();
    final decimalBuffer = StringBuffer();
    var significantBeforeCursor = 0;

    for (var i = 0; i < raw.length; i++) {
      final char = raw[i];
      final beforeCursor = i < rawCursor;

      if (allowNegative && char == '-' && i == 0 && !isNegative) {
        isNegative = true;
        if (beforeCursor) significantBeforeCursor++;
        continue;
      }

      if (decimals > 0 && char == '.' && !hasDecimalPoint) {
        hasDecimalPoint = true;
        if (beforeCursor) significantBeforeCursor++;
        continue;
      }

      if (_isAsciiDigit(char)) {
        if (hasDecimalPoint) {
          if (decimalBuffer.length < decimals) {
            decimalBuffer.write(char);
            if (beforeCursor) significantBeforeCursor++;
          }
        } else {
          integerBuffer.write(char);
          if (beforeCursor) significantBeforeCursor++;
        }
      }
    }

    var integerDigits = integerBuffer.toString();
    if (integerDigits.length > 1 && integerDigits.startsWith('0')) {
      final trimmed = integerDigits.replaceFirst(RegExp(r'^0+'), '');
      final normalized = trimmed.isEmpty ? '0' : trimmed;
      final removedCount = integerDigits.length - normalized.length;
      final intStartSigIndex = isNegative ? 1 : 0;
      if (significantBeforeCursor > intStartSigIndex) {
        final digitsBeforeCursor = significantBeforeCursor - intStartSigIndex;
        final adjustedDigits = (digitsBeforeCursor - removedCount).clamp(0, normalized.length);
        significantBeforeCursor = intStartSigIndex + adjustedDigits;
      }
      integerDigits = normalized;
    }

    final groupedInteger = _groupIntegerDigits(integerDigits, groupSeparator);
    final resultBuffer = StringBuffer();
    if (isNegative) resultBuffer.write('-');
    resultBuffer.write(groupedInteger);
    if (hasDecimalPoint) {
      resultBuffer.write('.');
      resultBuffer.write(decimalBuffer.toString());
    }

    final formattedText = resultBuffer.toString();
    final targetOffset = _offsetForSignificantCount(
      formattedText,
      significantBeforeCursor,
      groupSeparator,
    ).clamp(0, formattedText.length);
    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: targetOffset),
      composing: TextRange.empty,
    );
  }

  /// Returns whether [char] is an ASCII digit (`0`-`9`).
  static bool _isAsciiDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  /// Inserts [separator] every three digits from the right of [digits].
  static String _groupIntegerDigits(String digits, String separator) {
    if (digits.length <= _thousandGroupSize) return digits;
    final buffer = StringBuffer();
    final remainder = digits.length % _thousandGroupSize;
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (i - remainder) % _thousandGroupSize == 0) {
        buffer.write(separator);
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Finds the character index in [formatted] immediately after [targetCount] non-separator characters.
  static int _offsetForSignificantCount(String formatted, int targetCount, String groupSeparator) {
    if (targetCount <= 0) return 0;
    var count = 0;
    for (var i = 0; i < formatted.length; i++) {
      if (formatted[i] != groupSeparator) {
        count++;
        if (count == targetCount) {
          return i + 1;
        }
      }
    }
    return formatted.length;
  }
}

/// Shared monetary amount input field that restricts input to numbers and formats thousand separators live.
class AppAmountField extends StatefulWidget {
  /// Creates a monetary amount input field.
  const AppAmountField({
    required this.controller,
    this.currencyCode,
    this.allowNegative = false,
    this.labelText,
    this.hintText,
    this.helperText,
    this.helperMaxLines,
    this.errorText,
    this.suffixText,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  /// Text controller owning the formatted monetary input string.
  final TextEditingController controller;

  /// Three-letter ISO 4217 currency code controlling decimal digits and thousand separator style.
  final String? currencyCode;

  /// Whether negative values (leading `-`) are permitted.
  final bool allowNegative;

  /// Optional floating field label.
  final String? labelText;

  /// Optional placeholder hint shown when empty.
  final String? hintText;

  /// Optional helper text shown below the field.
  final String? helperText;

  /// Optional max lines for [helperText].
  final int? helperMaxLines;

  /// Optional inline validation error text.
  final String? errorText;

  /// Optional trailing suffix text (typically the currency code).
  final String? suffixText;

  /// Whether the field accepts user input.
  final bool enabled;

  /// Whether the field requests focus automatically on mount.
  final bool autofocus;

  /// Keyboard action button displayed on soft keyboards.
  final TextInputAction? textInputAction;

  /// Callback invoked whenever the formatted amount text changes.
  final ValueChanged<String>? onChanged;

  /// Callback invoked when the user submits from the keyboard.
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppAmountField> createState() => _AppAmountFieldState();
}

class _AppAmountFieldState extends State<AppAmountField> {
  String get _effectiveCurrency => (widget.currencyCode != null && widget.currencyCode!.trim().isNotEmpty)
      ? widget.currencyCode!.trim().toUpperCase()
      : _defaultCurrencyCode;

  @override
  void initState() {
    super.initState();
    _syncFormattedText();
  }

  @override
  void didUpdateWidget(covariant AppAmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currencyCode != widget.currencyCode ||
        oldWidget.allowNegative != widget.allowNegative ||
        oldWidget.controller != widget.controller) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncFormattedText();
      });
    }
  }

  /// Ensures prefilled or programmatically assigned controller text is formatted with separators.
  void _syncFormattedText() {
    final current = widget.controller.text;
    if (current.isEmpty) return;
    final formatted = AmountInputFormatter(
      currencyCode: _effectiveCurrency,
      allowNegative: widget.allowNegative,
    ).formatText(current);
    widget.controller.setTextIfChanged(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final currency = _effectiveCurrency;
    final decimals = currencyDecimalDigits(currency);

    return TextField(
      controller: widget.controller,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.numberWithOptions(decimal: decimals > 0, signed: widget.allowNegative),
      inputFormatters: [AmountInputFormatter(currencyCode: currency, allowNegative: widget.allowNegative)],
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        helperText: widget.helperText,
        helperMaxLines: widget.helperMaxLines,
        errorText: widget.errorText,
        suffixText: widget.suffixText,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
