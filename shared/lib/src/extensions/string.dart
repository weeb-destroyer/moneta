/// Common text transformations used across packages.
extension StringExtensions on String {
  /// Returns this string with its first character converted to uppercase.
  ///
  /// The remaining characters are left unchanged. An empty string is returned
  /// unchanged.
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Returns a normalized, lowercase representation of this string.
  ///
  /// Leading and trailing whitespace is removed, and each internal sequence of
  /// whitespace characters is replaced with one space before lowercasing.
  String normalize() {
    return trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  }
}
