part of 'home_bloc.dart';

/// Events handled by [HomeBloc].
@freezed
abstract class HomeEvent with _$HomeEvent {
  /// Loads the currently authenticated user's session details.
  const factory HomeEvent.started() = _HomeStarted;

  /// Switches the active workspace navigation section.
  const factory HomeEvent.sectionSelected(HomeSection section) = _HomeSectionSelected;

  /// Signs the user out of the active Firebase Auth session.
  const factory HomeEvent.signOutRequested() = _HomeSignOutRequested;
}
