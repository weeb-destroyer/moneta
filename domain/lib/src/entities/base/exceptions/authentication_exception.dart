import 'base_exception.dart';

/// An error indicating that stored credentials are no longer usable.
final class AuthenticationException implements BaseException {
  /// Creates an invalid-token error with optional diagnostic [message].
  const AuthenticationException(this.message);

  /// The diagnostic reason the token is invalid.
  @override
  final String message;

  @override
  String toString() => 'AuthenticationException: $message';
}
