import 'package:intl/intl.dart';

/// Pattern-based date formatting helpers for [DateTime] values.
extension DateTimeExtensions on DateTime {
  /// A date string for this value using the provided [pattern].
  ///
  /// The caller provides [pattern] so presentation layers can source the format
  /// from localization without coupling shared code to app-specific l10n APIs.
  String toFormattedDate(String pattern, {String? localeName}) {
    return DateFormat(pattern, localeName).format(this);
  }
}
