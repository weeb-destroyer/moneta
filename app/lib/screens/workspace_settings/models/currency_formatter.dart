/// Currencies that use zero fractional digits in minor-unit storage.
const _zeroDecimalCurrencies = {'VND', 'JPY', 'KRW', 'IDR', 'CLP', 'VUV', 'XAF', 'XOF'};

/// Thousand-grouping interval for integer digits.
const _thousandGroupSize = 3;

/// Divisor converting 2-decimal minor units to major units.
const _twoDecimalDivisor = 100;

/// Minimum fractional digit width for 2-decimal currencies.
const _twoDecimalWidth = 2;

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

  if (_zeroDecimalCurrencies.contains(code)) {
    final grouped = _groupDigits(absMinor.toString(), '.');
    return switch (code) {
      'VND' => '$sign$grouped ₫',
      'JPY' => '$sign¥$grouped',
      'KRW' => '$sign₩$grouped',
      _ => '$sign$grouped $code',
    };
  }

  final major = absMinor ~/ _twoDecimalDivisor;
  final minor = (absMinor % _twoDecimalDivisor).toString().padLeft(_twoDecimalWidth, '0');
  final groupedMajor = _groupDigits(major.toString(), ',');
  return switch (code) {
    'USD' => '$sign\$$groupedMajor.$minor',
    'EUR' => '$sign€$groupedMajor.$minor',
    'GBP' => '$sign£$groupedMajor.$minor',
    _ => '$sign$groupedMajor.$minor $code',
  };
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
