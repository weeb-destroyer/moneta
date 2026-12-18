import 'app_error.dart';

/// Common status enum and mixin for BLoC states.
enum AppStatus { initial, loading, success, failure }

/// Contract for BLoC states that expose operation status and presentation errors.
mixin AppStatusMixin {
  /// The current phase of the asynchronous operation.
  AppStatus get status;

  /// The presentation error emitted by the latest failed operation.
  AppError? get error;

  /// Whether no operation has started.
  bool get isInitial => status == AppStatus.initial;

  /// Whether an operation is running.
  bool get isLoading => status == AppStatus.loading;

  /// Whether the latest operation completed successfully.
  bool get isSuccess => status == AppStatus.success;

  /// Whether the latest operation failed.
  bool get isFailure => status == AppStatus.failure;
}
