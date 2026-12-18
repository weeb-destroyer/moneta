part of 'user.dart';

/// Base failure type for user profile operations.
abstract class UserFailure extends BaseFailure {
  /// Creates a user failure with its domain [code].
  const UserFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected user operation failure.
final class UserUnknownFailure extends UserFailure {
  /// Creates an unexpected user operation failure.
  const UserUnknownFailure({super.type, super.debugMessage}) : super('USER_UNKNOWN_FAILURE');
}
