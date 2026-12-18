import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'user_orm.dart';

/// Persists the signed-in user's cached profile in [FlutterSecureStorage].
class UserManager {
  /// Key for the JSON-encoded cached user profile.
  static const _userKey = 'user_profile';

  /// Secure storage backing cached user data.
  final FlutterSecureStorage _storage;

  /// Creates a profile manager backed by [_storage].
  UserManager(this._storage);

  /// Returns the cached profile, or `null` when absent or malformed.
  Future<UserOrm?> getCurrent() async {
    final encoded = await _storage.read(key: _userKey);
    if (encoded == null || encoded.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map<String, dynamic>) return null;
      return UserOrm.fromJson(decoded);
    } on FormatException {
      return null;
    }
  }

  /// Persists [user] in secure storage.
  Future<void> save(UserOrm user) => _storage.write(key: _userKey, value: jsonEncode(user.toJson()));

  /// Removes the cached user profile from secure storage.
  Future<void> clear() => _storage.delete(key: _userKey);
}
