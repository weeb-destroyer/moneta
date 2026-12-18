part of 'app_bloc.dart';

/// Authentication phase used for application routing.
enum AppAuthStatus { initial, authenticated, unauthenticated, sessionExpired }

/// Shared application authentication snapshot.
@freezed
abstract class AppState with _$AppState {
  /// Creates an application snapshot.
  const factory AppState({
    /// Session phase used to select the authentication or authenticated routes.
    @Default(AppAuthStatus.initial) AppAuthStatus authStatus,
  }) = _AppState;
}
