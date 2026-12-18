part of 'app_bloc.dart';

/// Application session lifecycle commands.
@freezed
class AppEvent with _$AppEvent {
  /// Starts observing the current session.
  const factory AppEvent.started() = _Started;

  /// Applies a session status published by the session repository.
  const factory AppEvent.sessionChanged(SessionStatus status) = _SessionChanged;
}
