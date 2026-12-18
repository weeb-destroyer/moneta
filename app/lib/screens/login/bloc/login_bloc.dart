import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/base.dart';

part 'login_event.dart';
part 'login_state.dart';
part 'login_bloc.freezed.dart';

/// Manages Google sign-in requests through Firebase Authentication.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  /// Session operations used by this authentication flow.
  final SessionRepository _sessionRepository;

  /// Creates the login BLoC.
  LoginBloc(this._sessionRepository) : super(LoginState()) {
    on<_GoogleSignInRequested>(_onGoogleSignInRequested);
  }

  /// Starts Google authentication and exposes loading, success, cancellation, or error state.
  Future<void> _onGoogleSignInRequested(_GoogleSignInRequested event, Emitter<LoginState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, error: null));
    final result = await _sessionRepository.signInWithGoogle().run();

    result.fold((failure) {
      if (failure is SessionSignInCancelledFailure) {
        emit(state.copyWith(status: AppStatus.initial, error: null));
        return;
      }
      emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError()));
    }, (_) => emit(state.copyWith(status: AppStatus.success, error: null)));
  }
}
