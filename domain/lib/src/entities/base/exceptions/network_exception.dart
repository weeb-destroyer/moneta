import 'base_exception.dart';

/// An error indicating that network transport failed.
final class NetworkException implements BaseException {
  /// Creates an error with diagnostic [message].
  const NetworkException(this.message);

  /// The diagnostic reason that network access is unavailable.
  @override
  final String message;

  @override
  String toString() => 'NetworkException: $message';
}
