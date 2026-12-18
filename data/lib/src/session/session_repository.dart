import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// A Firebase Authentication-backed implementation of [SessionRepository].
///
/// Uses Google Sign-In through Firebase Auth to establish sessions and exposes
/// authentication lifecycle updates from [firebase_auth.FirebaseAuth.authStateChanges].
@Injectable(as: SessionRepository)
class SessionRepositoryImpl extends SessionRepository {
  /// Firebase Auth error code when the user closes the sign-in popup.
  static const _popupClosedByUserCode = 'popup-closed-by-user';

  /// Firebase Auth error code when a duplicate popup request cancels the prior one.
  static const _cancelledPopupRequestCode = 'cancelled-popup-request';

  /// Firebase Auth error code when the user cancels a native/web OAuth context.
  static const _webContextCancelledCode = 'web-context-cancelled';

  /// Firebase Auth error code when the browser blocks the OAuth popup window.
  static const _popupBlockedCode = 'popup-blocked';

  /// Firebase Auth error code when the authenticated account has been disabled.
  static const _userDisabledCode = 'user-disabled';

  /// Firebase Auth error code when the email already belongs to another provider.
  static const _accountExistsWithDifferentCredentialCode = 'account-exists-with-different-credential';

  /// Firebase Auth error code when the network request fails.
  static const _networkRequestFailedCode = 'network-request-failed';

  /// OAuth parameter forcing Google to display the account chooser on sign-in.
  static const _googlePromptCustomParameters = {'prompt': 'select_account'};

  /// Firebase Authentication SDK instance.
  final firebase_auth.FirebaseAuth _firebaseAuth;

  /// Whether web popup authentication should be used instead of native provider sign-in.
  final bool _isWeb;

  /// Creates a Firebase Auth-backed session repository for the current platform.
  @factoryMethod
  SessionRepositoryImpl(this._firebaseAuth) : _isWeb = kIsWeb;

  /// Creates a session repository with an explicit platform mode for testing.
  @visibleForTesting
  SessionRepositoryImpl.forPlatform(this._firebaseAuth, {required bool isWeb}) : _isWeb = isWeb;

  /// Signs in using Google through Firebase Auth and maps the authenticated user.
  @override
  TaskEither<SessionFailure, Session> signInWithGoogle() {
    return safeCall(() async {
      final provider = firebase_auth.GoogleAuthProvider()..setCustomParameters(_googlePromptCustomParameters);
      final credential = _isWeb
          ? await _firebaseAuth.signInWithPopup(provider)
          : await _firebaseAuth.signInWithProvider(provider);
      final user = credential.user;
      if (user == null) {
        throw const AuthenticationException('Firebase sign-in returned no authenticated user.');
      }
      return _mapUser(user);
    }, onError: _mapFailure);
  }

  /// Reads the currently authenticated Firebase user as a domain [Session].
  @override
  TaskEither<SessionFailure, Session?> getCurrent() {
    return safeCall(() async {
      final user = _firebaseAuth.currentUser;
      return user == null ? null : _mapUser(user);
    }, onError: _mapFailure);
  }

  /// Signs out of Firebase Auth and clears the active authentication session.
  @override
  TaskEither<SessionFailure, Unit> revoke() {
    return safeCall(() async {
      await _firebaseAuth.signOut();
      return unit;
    }, onError: _mapFailure);
  }

  /// Streams authentication lifecycle updates derived from Firebase Auth state changes.
  @override
  Stream<Either<SessionFailure, SessionStatus>> watchStatus() {
    return safeStream(
      _firebaseAuth.authStateChanges().map(
        (user) => user == null ? SessionStatus.unauthenticated : SessionStatus.authenticated,
      ),
      onError: _mapFailure,
    );
  }

  /// Converts Firebase Auth errors and other exceptions into domain [SessionFailure] values.
  SessionFailure _mapFailure(Object error) {
    if (error is firebase_auth.FirebaseAuthException) {
      return switch (error.code) {
        _popupClosedByUserCode ||
        _cancelledPopupRequestCode ||
        _webContextCancelledCode => const SessionSignInCancelledFailure(),
        _popupBlockedCode => const SessionPopupBlockedFailure(),
        _userDisabledCode => const SessionUserDisabledFailure(),
        _accountExistsWithDifferentCredentialCode => const SessionAccountExistsWithDifferentCredentialFailure(),
        _networkRequestFailedCode => SessionDefaultFailure(
          type: FailureType.network,
          debugMessage: error.message ?? error.code,
        ),
        _ => SessionDefaultFailure(type: FailureType.unknown, debugMessage: '${error.code}: ${error.message ?? ''}'),
      };
    }
    return provideDefaultFailure(error);
  }

  /// Converts a Firebase Auth [user] into a domain [Session].
  Session _mapUser(firebase_auth.User user) {
    return Session(
      userId: user.uid,
      email: _normalizeOptionalText(user.email),
      displayName: _normalizeOptionalText(user.displayName),
      photoUrl: _normalizeOptionalText(user.photoURL),
    );
  }

  /// Returns [value] trimmed, or `null` when absent or blank.
  String? _normalizeOptionalText(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  @override
  SessionFailure provideDefaultFailure(Object error) {
    return SessionDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
