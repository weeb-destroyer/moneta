import 'package:domain/domain.dart';

/// A localized-message-independent error emitted by presentation state.
final class AppError {
  /// Creates an error with the given presentation [type] and optional domain [code].
  const AppError(this.type, {this.code});

  /// Category used to select localized presentation content.
  final FailureType type;

  /// Stable domain identifier for a custom error, or `null` for generic errors.
  final String? code;

  @override
  bool operator ==(Object other) => other is AppError && other.type == type && other.code == code;

  @override
  int get hashCode => Object.hash(type, code);

  @override
  String toString() {
    return 'Error code: $code - Error type: ${type.name}';
  }
}

/// Maps domain failures to reusable presentation errors.
extension BaseFailureUiErrorMapping on BaseFailure {
  /// The presentation error corresponding to this failure's [BaseFailure.type].
  AppError toAppError() {
    return switch (type) {
      FailureType.network => const AppError(FailureType.network),
      FailureType.unknown => const AppError(FailureType.unknown),
      FailureType.custom => AppError(FailureType.custom, code: code),
    };
  }
}
