part of 'login_bloc.dart';

/// Presentation state for the login flow.
@freezed
abstract class LoginState with _$LoginState, AppStatusMixin {
  const LoginState._();

  /// Creates the login presentation state.
  factory LoginState({
    @Default(AppStatus.initial) AppStatus status,

    /// Presentation error emitted by the most recent login attempt.
    AppError? error,
  }) = _LoginState;
}
