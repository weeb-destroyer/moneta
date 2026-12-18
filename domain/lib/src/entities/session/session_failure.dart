part of 'session.dart';

/// Base failure type for authentication and session lifecycle operations.
abstract class SessionFailure extends BaseFailure {
  /// Creates a session failure with a stable [code] and category [type].
  const SessionFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected session operation failure.
final class SessionDefaultFailure extends SessionFailure {
  /// Creates a default session failure.
  const SessionDefaultFailure({super.type, super.debugMessage}) : super('SESSION_DEFAULT_FAILURE');
}

/// A sign-in failure emitted when the user cancels or dismisses the authentication flow.
final class SessionSignInCancelledFailure extends SessionFailure {
  /// Stable identifier for a user-cancelled sign-in attempt.
  static const failureCode = 'SESSION_SIGN_IN_CANCELLED';

  /// Creates a cancelled sign-in failure.
  const SessionSignInCancelledFailure() : super(failureCode, type: FailureType.custom);
}

/// A sign-in failure caused by the browser blocking the OAuth popup window.
final class SessionPopupBlockedFailure extends SessionFailure {
  /// Stable identifier for a blocked sign-in popup.
  static const failureCode = 'SESSION_POPUP_BLOCKED';

  /// Creates a popup-blocked failure.
  const SessionPopupBlockedFailure() : super(failureCode, type: FailureType.custom);
}

/// A sign-in failure caused by a disabled Firebase account.
final class SessionUserDisabledFailure extends SessionFailure {
  /// Stable identifier for a disabled account.
  static const failureCode = 'SESSION_USER_DISABLED';

  /// Creates a disabled-account failure.
  const SessionUserDisabledFailure() : super(failureCode, type: FailureType.custom);
}

/// A sign-in failure caused by an email already linked to another sign-in provider.
final class SessionAccountExistsWithDifferentCredentialFailure extends SessionFailure {
  /// Stable identifier for an account-provider conflict.
  static const failureCode = 'SESSION_ACCOUNT_EXISTS_WITH_DIFFERENT_CREDENTIAL';

  /// Creates an account-provider conflict failure.
  const SessionAccountExistsWithDifferentCredentialFailure() : super(failureCode, type: FailureType.custom);
}
