/// Mapping from accented lowercase Latin and Vietnamese characters to ASCII base letters.
const _diacriticReplacements = <String, String>{
  'à': 'a',
  'á': 'a',
  'ạ': 'a',
  'ả': 'a',
  'ã': 'a',
  'â': 'a',
  'ầ': 'a',
  'ấ': 'a',
  'ậ': 'a',
  'ẩ': 'a',
  'ẫ': 'a',
  'ă': 'a',
  'ằ': 'a',
  'ắ': 'a',
  'ặ': 'a',
  'ẳ': 'a',
  'ẵ': 'a',
  'è': 'e',
  'é': 'e',
  'ẹ': 'e',
  'ẻ': 'e',
  'ẽ': 'e',
  'ê': 'e',
  'ề': 'e',
  'ế': 'e',
  'ệ': 'e',
  'ể': 'e',
  'ễ': 'e',
  'ì': 'i',
  'í': 'i',
  'ị': 'i',
  'ỉ': 'i',
  'ĩ': 'i',
  'ò': 'o',
  'ó': 'o',
  'ọ': 'o',
  'ỏ': 'o',
  'õ': 'o',
  'ô': 'o',
  'ồ': 'o',
  'ố': 'o',
  'ộ': 'o',
  'ổ': 'o',
  'ỗ': 'o',
  'ơ': 'o',
  'ờ': 'o',
  'ớ': 'o',
  'ợ': 'o',
  'ở': 'o',
  'ỡ': 'o',
  'ù': 'u',
  'ú': 'u',
  'ụ': 'u',
  'ủ': 'u',
  'ũ': 'u',
  'ư': 'u',
  'ừ': 'u',
  'ứ': 'u',
  'ự': 'u',
  'ử': 'u',
  'ữ': 'u',
  'ỳ': 'y',
  'ý': 'y',
  'ỵ': 'y',
  'ỷ': 'y',
  'ỹ': 'y',
  'đ': 'd',
};

/// Matches Unicode combining diacritical marks (e.g. NFD-decomposed Vietnamese text).
final _combiningDiacriticsPattern = RegExp(r'[\u0300-\u036f]');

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

  /// Returns a diacritic-stripped, lowercase, whitespace-collapsed string for search matching.
  ///
  /// Matches the normalization performed by `public.normalize_search_text` in PostgreSQL,
  /// including Vietnamese `đ` to `d` folding and stripping NFD combining marks.
  String normalizeForSearch() {
    final base = normalize().replaceAll(_combiningDiacriticsPattern, '');
    if (base.isEmpty) return base;
    final buffer = StringBuffer();
    for (var i = 0; i < base.length; i++) {
      final char = base[i];
      buffer.write(_diacriticReplacements[char] ?? char);
    }
    return buffer.toString();
  }
}
