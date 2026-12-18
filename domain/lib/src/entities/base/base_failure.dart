import 'exceptions/exceptions.dart';

/// Failure categories that presentation layers can handle consistently.
enum FailureType {
  /// A failure without a more specific cross-cutting category.
  unknown,

  /// A failure caused by unavailable or interrupted network transport.
  network,

  /// A feature-specific failure identified by its stable domain code.
  custom,
}

/// Base value returned when a domain operation cannot complete.
abstract class BaseFailure {
  /// Stable machine-readable identifier for the failure.
  final String code;

  /// Broad category used for cross-feature failure handling.
  final FailureType type;

  /// Diagnostic detail that must not be shown directly to users.
  final String? debugMessage;

  /// Creates a failure with a stable [code] and cross-cutting [type].
  const BaseFailure(this.code, {this.type = FailureType.unknown, this.debugMessage});
}

/// Returns the cross-cutting category represented by [error].
FailureType failureTypeFromError(Object error) {
  return error is NetworkException ? FailureType.network : FailureType.unknown;
}
