import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../base/base.dart';

part 'home_event.dart';
part 'home_state.dart';
part 'home_bloc.freezed.dart';

/// Loads the signed-in account details and handles sign-out requests.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  /// Session operations used to inspect and revoke the active session.
  final SessionRepository _sessionRepository;

  /// Creates the home BLoC.
  HomeBloc(this._sessionRepository) : super(const HomeState()) {
    on<_HomeStarted>(_onStarted);
    on<_HomeSectionSelected>(_onSectionSelected);
    on<_HomeSignOutRequested>(_onSignOutRequested);
  }

  /// Updates the active sidebar navigation section.
  void _onSectionSelected(_HomeSectionSelected event, Emitter<HomeState> emit) {
    if (state.activeSection == event.section) return;
    emit(state.copyWith(activeSection: event.section));
  }

  /// Loads the currently authenticated session snapshot.
  Future<void> _onStarted(_HomeStarted event, Emitter<HomeState> emit) async {
    if (state.isLoading) return;

    emit(state.copyWith(status: AppStatus.loading, error: null, operation: HomeOperation.loadingSession));
    final result = await _sessionRepository.getCurrent().run();

    result.fold(
      (failure) =>
          emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError(), operation: HomeOperation.none)),
      (session) =>
          emit(state.copyWith(status: AppStatus.success, error: null, session: session, operation: HomeOperation.none)),
    );
  }

  /// Signs out of Firebase Auth; routing back to login is coordinated by `AppBloc`.
  Future<void> _onSignOutRequested(_HomeSignOutRequested event, Emitter<HomeState> emit) async {
    if (state.isSigningOut) return;

    emit(state.copyWith(status: AppStatus.loading, error: null, operation: HomeOperation.signingOut));
    final result = await _sessionRepository.revoke().run();

    result.fold(
      (failure) =>
          emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError(), operation: HomeOperation.none)),
      (_) => emit(state.copyWith(status: AppStatus.success, error: null, session: null, operation: HomeOperation.none)),
    );
  }
}
