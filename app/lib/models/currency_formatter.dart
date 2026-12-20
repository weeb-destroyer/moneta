import 'dart:math' as math;

/// Currencies that use zero fractional digits in minor-unit storage.
const _zeroDecimalCurrencies = {'VND', 'JPY', 'KRW', 'IDR', 'CLP', 'VUV', 'XAF', 'XOF'};

/// Thousand-grouping interval for integer digits.
const _thousandGroupSize = 3;

/// Number of fractional digits for standard decimal currencies.
const _twoDecimalDigits = 2;

/// Divisor converting 2-decimal minor units to major units.
const _twoDecimalDivisor = 100;

/// Base-10 radix for minor-unit scale conversion.
const _decimalBase = 10;

/// Returns the number of fractional digits stored in minor units for [currencyCode].
int currencyDecimalDigits(String currencyCode) {
  return _zeroDecimalCurrencies.contains(currencyCode.toUpperCase()) ? 0 : _twoDecimalDigits;
}

/// Formats an integer minor-unit amount into a human-readable currency string.
///
/// Zero-decimal currencies such as `VND` render with dot thousand separators
/// and a trailing currency symbol (for example `1.500.000 ₫`). Two-decimal
/// currencies render with comma thousand separators and two fractional digits
/// (for example `$24,850.00`).
String formatMinorCurrency(int minorAmount, String currencyCode) {
  final code = currencyCode.toUpperCase();
  final isNegative = minorAmount < 0;
  final absMinor = minorAmount.abs();
  final sign = isNegative ? '-' : '';

  if (currencyDecimalDigits(code) == 0) {
    final grouped = _groupDigits(absMinor.toString(), '.');
    return switch (code) {
      'VND' => '$sign$grouped ₫',
      'JPY' => '$sign¥$grouped',
      'KRW' => '$sign₩$grouped',
      _ => '$sign$grouped $code',
    };
  }

  final major = absMinor ~/ _twoDecimalDivisor;
  final minor = (absMinor % _twoDecimalDivisor).toString().padLeft(_twoDecimalDigits, '0');
  final groupedMajor = _groupDigits(major.toString(), ',');
  return switch (code) {
    'USD' => '$sign\$$groupedMajor.$minor',
    'EUR' => '$sign€$groupedMajor.$minor',
    'GBP' => '$sign£$groupedMajor.$minor',
    _ => '$sign$groupedMajor.$minor $code',
  };
}

/// Parses a user-entered positive monetary string into minor units for [currencyCode].
///
/// Returns `null` when [rawInput] is empty, malformed, or not strictly positive.
int? parseAmountToMinor(String rawInput, String currencyCode) {
  final parsed = parseSignedAmountToMinor(rawInput, currencyCode);
  return parsed != null && parsed > 0 ? parsed : null;
}

/// Parses a user-entered signed (negative, zero, or positive) monetary string into minor units for [currencyCode].
///
/// Returns `null` when [rawInput] is empty or malformed.
int? parseSignedAmountToMinor(String rawInput, String currencyCode) {
  final cleaned = rawInput.trim().replaceAll(RegExp(r'[\s₫$€£¥₩]'), '');
  if (cleaned.isEmpty) return null;

  var isNegative = false;
  var unsigned = cleaned;
  if (unsigned.startsWith('-')) {
    isNegative = true;
    unsigned = unsigned.substring(1);
  } else if (unsigned.startsWith('+')) {
    unsigned = unsigned.substring(1);
  }
  if (unsigned.isEmpty) return null;

  final decimals = currencyDecimalDigits(currencyCode);
  if (decimals == 0) {
    final digitsOnly = unsigned.replaceAll(RegExp(r'[.,_]'), '');
    if (digitsOnly.isEmpty || !RegExp(r'^\d+$').hasMatch(digitsOnly)) return null;
    final parsed = int.tryParse(digitsOnly);
    if (parsed == null) return null;
    return isNegative ? -parsed : parsed;
  }

  final lastDot = unsigned.lastIndexOf('.');
  final lastComma = unsigned.lastIndexOf(',');
  final separatorIndex = math.max(lastDot, lastComma);

  String majorPart;
  String minorPart;
  if (separatorIndex >= 0 && unsigned.length - separatorIndex - 1 <= decimals) {
    majorPart = unsigned.substring(0, separatorIndex).replaceAll(RegExp(r'[.,_]'), '');
    minorPart = unsigned.substring(separatorIndex + 1);
  } else {
    majorPart = unsigned.replaceAll(RegExp(r'[.,_]'), '');
    minorPart = '';
  }

  if (majorPart.isEmpty && minorPart.isEmpty) return null;
  if (majorPart.isNotEmpty && !RegExp(r'^\d+$').hasMatch(majorPart)) return null;
  if (minorPart.isNotEmpty && !RegExp(r'^\d+$').hasMatch(minorPart)) return null;

  final major = majorPart.isEmpty ? 0 : int.tryParse(majorPart);
  if (major == null) return null;
  final paddedMinor = minorPart.padRight(decimals, '0');
  final minor = int.tryParse(paddedMinor);
  if (minor == null) return null;

  final scale = math.pow(_decimalBase, decimals).toInt();
  final total = major * scale + minor;
  return isNegative ? -total : total;
}

/// Formats [minorAmount] as a plain numeric string suitable for prefilling editable text fields.
String formatMinorAmountForInput(int minorAmount, String currencyCode) {
  final decimals = currencyDecimalDigits(currencyCode);
  if (decimals == 0) {
    return minorAmount.toString();
  }

  final sign = minorAmount < 0 ? '-' : '';
  final absMinor = minorAmount.abs();
  final scale = math.pow(_decimalBase, decimals).toInt();
  final major = absMinor ~/ scale;
  final minor = (absMinor % scale).toString().padLeft(decimals, '0');
  return '$sign$major.$minor';
}

/// Parses a user-entered positive decimal exchange rate string, returning `null` when invalid.
double? parsePositiveExchangeRate(String rawInput) {
  final normalized = rawInput.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  final parsed = double.tryParse(normalized);
  if (parsed == null || !parsed.isFinite || parsed <= 0) return null;
  return parsed;
}

/// Converts [amountMinor] in [sourceCurrencyCode] to minor units in [baseCurrencyCode] using [exchangeRate].
int computeBaseAmountMinor({
  required int amountMinor,
  required String sourceCurrencyCode,
  required String baseCurrencyCode,
  required double exchangeRate,
}) {
  final sourceCode = sourceCurrencyCode.toUpperCase();
  final baseCode = baseCurrencyCode.toUpperCase();
  if (sourceCode == baseCode) return amountMinor;

  final sourceScale = math.pow(_decimalBase, currencyDecimalDigits(sourceCode));
  final baseScale = math.pow(_decimalBase, currencyDecimalDigits(baseCode));
  final majorSource = amountMinor / sourceScale;
  final convertedMinor = (majorSource * exchangeRate * baseScale).round();
  return convertedMinor > 0 ? convertedMinor : 1;
}

/// Inserts [separator] every three digits from the right of [digits].
String _groupDigits(String digits, String separator) {
  if (digits.length <= _thousandGroupSize) return digits;

  final buffer = StringBuffer();
  final remainder = digits.length % _thousandGroupSize;
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (index - remainder) % _thousandGroupSize == 0) {
      buffer.write(separator);
    }
    buffer.write(digits[index]);
  }
  return buffer.toString();
}
