import '../../../models/models.dart';

/// Default quick-pick minor-unit amounts for `VND` when the amount field is empty.
const _vndPresetAmounts = <int>[20000, 50000, 100000, 200000, 500000];

/// Default quick-pick minor-unit amounts for `JPY` when the amount field is empty.
const _jpyPresetAmounts = <int>[500, 1000, 2000, 5000, 10000];

/// Default quick-pick minor-unit amounts for `KRW` when the amount field is empty.
const _krwPresetAmounts = <int>[1000, 5000, 10000, 50000];

/// Default quick-pick minor-unit amounts for two-decimal currencies (e.g. `USD` 10, 20, 50, 100).
const _decimalPresetAmounts = <int>[1000, 2000, 5000, 10000];

/// Magnitude multipliers applied to small integer inputs in zero-decimal currencies.
const _zeroDecimalMultipliers = <int>[1000, 10000, 100000, 1000000];

/// Threshold at or above which zero-decimal inputs are assumed complete and no multiplier chips are shown.
const _zeroDecimalMultiplierStopThreshold = 1000000;

/// Upper bound for generated suggestion amounts to avoid unwieldy numbers.
const _maxSuggestedMinor = 10000000000;

/// Maximum number of suggestion chips returned for a single input state.
const _maxSuggestions = 4;

/// Returns suggested minor-unit amounts for the amount input field based on [rawInput] and [currencyCode].
///
/// For empty input, returns common preset amounts for [currencyCode]. For small positive integers in
/// zero-decimal currencies such as `VND`, returns scaled magnitude suggestions (for example `50` ->
/// `50,000`, `500,000`, `5,000,000`, `50,000,000`).
List<int> suggestAmountsMinor({required String rawInput, required String currencyCode}) {
  final code = currencyCode.toUpperCase();
  if (code.isEmpty) return const <int>[];

  final isZeroDecimal = currencyDecimalDigits(code) == 0;
  final trimmed = rawInput.trim();
  if (trimmed.isEmpty) {
    if (!isZeroDecimal) return _decimalPresetAmounts;
    return switch (code) {
      'VND' => _vndPresetAmounts,
      'JPY' => _jpyPresetAmounts,
      'KRW' => _krwPresetAmounts,
      _ => const <int>[],
    };
  }

  if (!isZeroDecimal) return const <int>[];

  final parsed = parseAmountToMinor(trimmed, code);
  if (parsed == null || parsed >= _zeroDecimalMultiplierStopThreshold) {
    return const <int>[];
  }

  final suggestions = <int>[];
  for (final multiplier in _zeroDecimalMultipliers) {
    final candidate = parsed * multiplier;
    if (candidate > parsed && candidate <= _maxSuggestedMinor) {
      suggestions.add(candidate);
      if (suggestions.length >= _maxSuggestions) break;
    }
  }
  return suggestions;
}
