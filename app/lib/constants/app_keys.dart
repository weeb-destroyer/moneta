/// Stable widget identities shared across screens and tests.
abstract final class AppKeys {
  /// Widget identities for the login screen.
  static const login = _LoginKeys();

  /// Widget identities for the home screen.
  static const home = _HomeKeys();
}

/// Stable identities for the login flow.
class _LoginKeys {
  /// Creates login widget identities.
  const _LoginKeys();

  /// Identifies the Google sign-in button.
  String get googleSignInButton => 'loginGoogleSignInButton';

  /// Identifies the top-bar language selector button.
  String get languageSelector => 'loginLanguageSelector';

  /// Identifies the top-bar appearance toggle button.
  String get themeToggle => 'loginThemeToggle';
}

/// Stable identities for the authenticated home screen.
class _HomeKeys {
  /// Creates home widget identities.
  const _HomeKeys();

  /// Identifies the sign-out action button.
  String get signOutButton => 'homeSignOutButton';
}
