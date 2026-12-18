import 'dart:async';

import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_event.dart';
part 'app_state.dart';
part 'app_bloc.freezed.dart';

/// Coordinates application-wide session routing.
class AppBloc extends Bloc<AppEvent, AppState> {
  /// Observes session changes for the lifetime of the application.
  AppBloc(this._sessionRepository) : super(const AppState()) {
    on<_Started>(_onStarted);
    on<_SessionChanged>(_onSessionChanged);
  }

  /// Source of authentication lifecycle changes.
  final SessionRepository _sessionRepository;

  /// Single session subscription owned by the application BLoC.
  StreamSubscription<Either<SessionFailure, SessionStatus>>? _sessionSubscription;

  /// Starts observing the session once for this application instance.
  void _onStarted(_Started event, Emitter<AppState> emit) {
    if (_sessionSubscription != null) return;
    _sessionSubscription = _sessionRepository.watchStatus().listen((result) {
      result.fold(
        (_) => add(const AppEvent.sessionChanged(SessionStatus.unauthenticated)),
        (status) => add(AppEvent.sessionChanged(status)),
      );
    });
  }

  /// Maps domain session status into application authentication routing status.
  void _onSessionChanged(_SessionChanged event, Emitter<AppState> emit) {
    emit(
      AppState(
        authStatus: switch (event.status) {
          SessionStatus.authenticated => AppAuthStatus.authenticated,
          SessionStatus.expired => AppAuthStatus.sessionExpired,
          SessionStatus.unauthenticated => AppAuthStatus.unauthenticated,
        },
      ),
    );
  }

  @override
  Future<void> close() async {
    await _sessionSubscription?.cancel();
    return super.close();
  }
}
