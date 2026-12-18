import 'base_exception.dart';

/// An error indicating that some database operation failed.
final class DatabaseException implements BaseException {
  /// Creates an error with diagnostic [message].
  const DatabaseException(this.message);

  /// The diagnostic reason that database access is unavailable.
  @override
  final String message;

  @override
  String toString() => 'DatabaseException: $message';
}
