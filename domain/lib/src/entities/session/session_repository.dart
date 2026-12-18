part of 'session.dart';

/// Contract for authenticating, inspecting, and revoking the user session.
abstract class SessionRepository extends BaseRepository<SessionFailure> {
  /// Signs in with a Google account through Firebase Auth.
  TaskEither<SessionFailure, Session> signInWithGoogle();

  /// Returns the currently authenticated session, or `null` when signed out.
  TaskEither<SessionFailure, Session?> getCurrent();

  /// Revokes the active authenticated session.
  TaskEither<SessionFailure, Unit> revoke();

  /// Emits session lifecycle status changes over time.
  Stream<Either<SessionFailure, SessionStatus>> watchStatus();
}
