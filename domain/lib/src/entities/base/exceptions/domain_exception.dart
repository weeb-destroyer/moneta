import 'base_exception.dart';

/// An error indicating that server-side operations failed.
final class DomainException implements BaseException {
  /// Creates an error with diagnostic [message].
  const DomainException(this.code);

  /// The diagnostic code of the domain error.
  final int code;

  /// A diagnostic representation containing the available [code].
  @override
  String toString() => 'DomainException: $code';

  @override
  String get message => code.toString();
}
