import 'package:intl/intl.dart';

/// Pattern-based number formatting helpers for [num] values.
extension NumExtensions on num {
  /// A decimal string for this value with locale-aware grouping separators.
  ///
  /// The caller provides [localeName] so presentation layers can source the
  /// active locale without coupling shared code to app-specific l10n APIs.
  String toFormattedDecimal({String? localeName}) {
    return NumberFormat.decimalPattern(localeName).format(this);
  }
}
