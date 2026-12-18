import 'base_exception.dart';

/// An error indicating that server-side operations failed.
final class ServerException implements BaseException {
  /// Creates an error with diagnostic [message].
  const ServerException(this.message);

  /// The diagnostic reason of the server error.
  @override
  final String message;

  @override
  String toString() => 'ServerException: $message';
}
