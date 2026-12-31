part of 'home_bloc.dart';

/// Primary navigation sections displayed in the authenticated sidebar.
enum HomeSection {
  /// Financial overview dashboard.
  overview,

  /// Transaction ledger view.
  ledger,

  /// Financial reports view.
  reports,

  /// Loans and repayments view.
  loans,

  /// Scheduled event reminders view.
  reminders,

  /// Workspace settings (ledgers, categories, and wallets).
  settings,
}

/// Asynchronous operation currently executing on the home screen.
enum HomeOperation {
  /// No operation is currently active.
  none,

  /// Loading the current authenticated session snapshot.
  loadingSession,

  /// Signing out of the current Firebase session.
  signingOut,
}

/// Presentation state for the authenticated home screen.
@freezed
abstract class HomeState with _$HomeState, AppStatusMixin {
  const HomeState._();

  /// Creates the home presentation state.
  const factory HomeState({
    /// Status of the most recent asynchronous home operation.
    @Default(AppStatus.initial) AppStatus status,

    /// Presentation error emitted by the most recent failed operation.
    AppError? error,

    /// Authenticated session details for the current user, when available.
    Session? session,

    /// Currently selected sidebar navigation section.
    @Default(HomeSection.overview) HomeSection activeSection,

    /// Operation currently in flight.
    @Default(HomeOperation.none) HomeOperation operation,
  }) = _HomeState;

  /// Whether a sign-out request is currently executing.
  bool get isSigningOut => isLoading && operation == HomeOperation.signingOut;
}
