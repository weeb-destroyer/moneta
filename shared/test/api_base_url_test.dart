import 'package:shared/shared.dart';
import 'package:test/test.dart';

void main() {
  test('normalizes whitespace, host case, and trailing slash', () {
    expect(normalizeApiBaseUrl(' https://EXAMPLE.test/api '), 'https://example.test/api/');
    expect(normalizeApiBaseUrl('http://example.test/'), 'http://example.test/');
  });

  for (final value in [
    '',
    '/api',
    'ftp://example.test/',
    'https:///api',
    'https://user:secret@example.test/',
    'https://example.test/?q=1',
    'https://example.test/#part',
  ]) {
    test('rejects invalid base URL $value', () {
      expect(() => normalizeApiBaseUrl(value), throwsArgumentError);
    });
  }
}
