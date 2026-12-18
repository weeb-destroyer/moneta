part of 'login_bloc.dart';

/// Events handled by [LoginBloc].
@freezed
abstract class LoginEvent with _$LoginEvent {
  /// Starts Google sign-in through Firebase Auth.
  const factory LoginEvent.googleSignInRequested() = _GoogleSignInRequested;
}
