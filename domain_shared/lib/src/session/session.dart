/// Describes whether the application has a usable authentication session.
///
/// This shared type crosses domain and data boundaries so session persistence,
/// use cases, and application routing can communicate without depending on one
/// another's implementation types.
enum SessionStatus {
  /// A session can authorize requests directly or renew its access token.
  authenticated,

  /// No active session is available, including after an explicit sign-out.
  unauthenticated,

  /// A previously active session is no longer renewable and requires sign-in.
  expired,
}
