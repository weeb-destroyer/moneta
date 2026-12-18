/// Validates and normalizes an absolute HTTP(S) API URL.
///
/// Rejects credentials, queries, fragments, and missing hosts. Throws an
/// [ArgumentError] for invalid input and appends a trailing slash when absent.
String normalizeApiBaseUrl(String value) {
  final normalized = tryNormalizeApiBaseUrl(value);
  if (normalized == null) {
    throw ArgumentError.value(
      value,
      'baseUrl',
      'Must be an absolute HTTP(S) URL without credentials, query or fragment.',
    );
  }
  return normalized;
}

/// Returns a normalized API URL, or null for invalid external configuration.
String? tryNormalizeApiBaseUrl(String value) {
  final trimmed = value.trim();
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      !uri.hasAuthority ||
      uri.host.isEmpty ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }
  return uri.replace(path: uri.path.endsWith('/') ? uri.path : '${uri.path}/').toString();
}
