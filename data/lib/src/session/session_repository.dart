import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// Internal exception signalling that the OAuth sign-in flow was cancelled or did not launch.
final class _OAuthCancelledException implements Exception {
  /// Creates an OAuth cancellation exception.
  const _OAuthCancelledException();
}

/// Signature for launching Supabase OAuth sign-in, injectable for unit tests.
typedef SupabaseOAuthLauncher =
    Future<bool> Function(
      supabase.OAuthProvider provider, {
      String? redirectTo,
      required supabase.LaunchMode authScreenLaunchMode,
      required Map<String, String> queryParams,
    });

/// A Supabase Auth-backed implementation of [SessionRepository].
///
/// Uses Google OAuth through Supabase Auth (`GoTrueClient`) to establish sessions
/// and exposes authentication lifecycle updates from [supabase.GoTrueClient.onAuthStateChange].
@Injectable(as: SessionRepository)
class SessionRepositoryImpl extends SessionRepository {
  /// Supabase Auth error code emitted when a user account has been banned or disabled.
  static const _userBannedCode = 'user_banned';

  /// Supabase Auth error code emitted when an identity is already linked to another account.
  static const _identityAlreadyExistsCode = 'identity_already_exists';

  /// Supabase Auth error code emitted when an email is already registered with another provider.
  static const _emailExistsCode = 'email_exists';

  /// OAuth query parameter forcing Google to display the account chooser on sign-in.
  static const _googlePromptQueryParameters = {'prompt': 'select_account'};

  /// Supabase GoTrue client managing OAuth sign-in, session persistence, and sign-out.
  final supabase.GoTrueClient _auth;

  /// Whether the app is running on Flutter Web.
  final bool _isWeb;

  /// Callback executing `GoTrueClient.signInWithOAuth` (an extension method on `GoTrueClient`).
  final SupabaseOAuthLauncher _launchOAuth;

  /// Explicit redirect URL override used in tests; defaults to `Uri.base.origin` on Web.
  final String? _webRedirectOrigin;

  /// Creates a Supabase Auth-backed session repository for the current platform.
  @factoryMethod
  SessionRepositoryImpl(this._auth)
    : _isWeb = kIsWeb,
      _launchOAuth = _defaultOAuthLauncher(_auth),
      _webRedirectOrigin = null;

  /// Creates a session repository with explicit platform mode and OAuth launcher for testing.
  @visibleForTesting
  SessionRepositoryImpl.forPlatform(
    this._auth, {
    required bool isWeb,
    SupabaseOAuthLauncher? launchOAuth,
    String? webRedirectOrigin,
  }) : _isWeb = isWeb,
       _launchOAuth = launchOAuth ?? _defaultOAuthLauncher(_auth),
       _webRedirectOrigin = webRedirectOrigin;

  /// Wraps `GoTrueClient.signInWithOAuth` in a testable [SupabaseOAuthLauncher].
  static SupabaseOAuthLauncher _defaultOAuthLauncher(supabase.GoTrueClient auth) {
    return (provider, {redirectTo, required authScreenLaunchMode, required queryParams}) {
      return auth.signInWithOAuth(
        provider,
        redirectTo: redirectTo,
        authScreenLaunchMode: authScreenLaunchMode,
        queryParams: queryParams,
      );
    };
  }

  /// Resolves the active web origin (`http`/`https`) for OAuth redirects.
  String? _resolveWebRedirectTo() {
    if (!_isWeb) return null;
    if (_webRedirectOrigin != null) return _webRedirectOrigin;
    final base = Uri.base;
    return base.scheme == 'http' || base.scheme == 'https' ? base.origin : null;
  }

  /// Initiates Google OAuth sign-in through Supabase Auth.
  ///
  /// On Web, passes `Uri.base.origin` as `redirectTo` so Supabase redirects back
  /// to the active app origin after Google OAuth, where `Supabase.initialize`
  /// completes the PKCE exchange and emits the signed-in state on [watchStatus].
  @override
  TaskEither<SessionFailure, Session> signInWithGoogle() {
    return safeCall(() async {
      final launched = await _launchOAuth(
        supabase.OAuthProvider.google,
        redirectTo: _resolveWebRedirectTo(),
        authScreenLaunchMode: _isWeb ? supabase.LaunchMode.platformDefault : supabase.LaunchMode.externalApplication,
        queryParams: _googlePromptQueryParameters,
      );
      if (!launched) {
        throw const _OAuthCancelledException();
      }
      final user = _auth.currentUser;
      return user == null ? const Session(userId: '') : _mapUser(user);
    }, onError: _mapFailure);
  }

  /// Reads the currently authenticated Supabase user as a domain [Session].
  @override
  TaskEither<SessionFailure, Session?> getCurrent() {
    return safeCall(() async {
      final user = _auth.currentUser;
      return user == null ? null : _mapUser(user);
    }, onError: _mapFailure);
  }

  /// Signs out of Supabase Auth and clears the persisted session.
  @override
  TaskEither<SessionFailure, Unit> revoke() {
    return safeCall(() async {
      await _auth.signOut();
      return unit;
    }, onError: _mapFailure);
  }

  /// Streams authentication lifecycle updates derived from Supabase Auth state changes.
  @override
  Stream<Either<SessionFailure, SessionStatus>> watchStatus() {
    return safeStream(
      _auth.onAuthStateChange.map(
        (state) => state.session == null ? SessionStatus.unauthenticated : SessionStatus.authenticated,
      ),
      onError: _mapFailure,
    );
  }

  /// Converts Supabase Auth errors and other exceptions into domain [SessionFailure] values.
  SessionFailure _mapFailure(Object error) {
    if (error is _OAuthCancelledException) {
      return const SessionSignInCancelledFailure();
    }
    if (error is supabase.AuthRetryableFetchException) {
      return SessionDefaultFailure(type: FailureType.network, debugMessage: error.message);
    }
    if (error is supabase.AuthException) {
      return switch (error.code) {
        _userBannedCode => const SessionUserDisabledFailure(),
        _identityAlreadyExistsCode || _emailExistsCode => const SessionAccountExistsWithDifferentCredentialFailure(),
        _ => SessionDefaultFailure(
          type: FailureType.unknown,
          debugMessage: error.code == null ? error.message : '${error.code}: ${error.message}',
        ),
      };
    }
    return provideDefaultFailure(error);
  }

  /// Converts a Supabase Auth [user] into a domain [Session].
  Session _mapUser(supabase.User user) {
    final metadata = user.userMetadata;
    final rawName = _metadataString(metadata, 'full_name') ?? _metadataString(metadata, 'name');
    final rawPhoto = _metadataString(metadata, 'avatar_url') ?? _metadataString(metadata, 'picture');

    return Session(
      userId: user.id,
      email: _normalizeOptionalText(user.email),
      displayName: _normalizeOptionalText(rawName),
      photoUrl: _normalizeOptionalText(rawPhoto),
    );
  }

  /// Extracts a string value for [key] from [metadata] when present.
  String? _metadataString(Map<String, dynamic>? metadata, String key) {
    final value = metadata?[key];
    return value is String ? value : null;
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
