# Authentication (Firebase Auth)

## Overview

Moneta authenticates users directly through Firebase Authentication using Google Sign-In. Firebase Auth is the single source of truth for session persistence, restoration on startup, and sign-out across the application.

## Supported Sign-In Methods

- **Google Sign-In** (`GoogleAuthProvider`):
  - On Flutter Web, authentication opens the Google OAuth popup (`signInWithPopup`) with `prompt=select_account` so users can choose which Google account to sign in with.
  - On non-web platforms, authentication delegates to Firebase's provider sign-in flow (`signInWithProvider`).
  - No passwords are stored or collected by Moneta.

## Session Lifecycle & Routing

1. **Startup**: `main.dart` initializes Firebase (`DefaultFirebaseOptions.currentPlatform`) and the DI graph without requiring Supabase credentials upfront (`SUPABASE_URL` and `SUPABASE_ANON_KEY` are only required when resolving a Supabase-backed remote client, which authenticates requests with the current Firebase Auth ID token).
2. **Observation**: `AppBloc` subscribes once to `SessionRepository.watchStatus()`, which maps `FirebaseAuth.authStateChanges()` to:
   - `SessionStatus.authenticated` when a Firebase user is present.
   - `SessionStatus.unauthenticated` when no Firebase user is present.
3. **Automatic Routing**:
   - `AppAuthStatus.authenticated` navigates to `HomeRoute` (`/home`), replacing the stack.
   - `AppAuthStatus.unauthenticated` (including after sign-out) navigates to `LoginRoute` (`/login`), replacing the stack.
   - `AppAuthStatus.sessionExpired` navigates to `LoginRoute` (`/login`) and displays the localized session-expired message. *(Reserved at the app-routing layer; `FirebaseAuth.authStateChanges()` currently emits only `authenticated` and `unauthenticated`.)*

## Account Summary & Sign-Out

- `HomeScreen` loads the active `Session` (`userId`, `displayName`, `email`, `photoUrl`) via `SessionRepository.getCurrent()`.
- Selecting **Sign out** calls `SessionRepository.revoke()`, which invokes `FirebaseAuth.signOut()`.
- On successful sign-out, `authStateChanges()` emits `null`, causing `AppBloc` to route the user back to `LoginRoute`.
- If sign-out fails, the error is surfaced via `BlocErrorListener` and the user stays on `HomeScreen` to retry.

## Error Handling Rules

| Firebase Auth Error Code | Domain Failure | UI Behavior |
| --- | --- | --- |
| `popup-closed-by-user`, `cancelled-popup-request`, `web-context-cancelled` | `SessionSignInCancelledFailure` | Reset `LoginBloc` to idle (`AppStatus.initial`) without showing an error snackbar. |
| `popup-blocked` | `SessionPopupBlockedFailure` | Show localized popup-blocked guidance via `BlocErrorListener`. |
| `user-disabled` | `SessionUserDisabledFailure` | Show localized disabled-account error via `BlocErrorListener`. |
| `account-exists-with-different-credential` | `SessionAccountExistsWithDifferentCredentialFailure` | Show localized provider-conflict error via `BlocErrorListener`. |
| `network-request-failed` | `SessionDefaultFailure(type: FailureType.network)` | Show shared localized network error message via `BlocErrorListener`. |
| Any other error or missing user | `SessionDefaultFailure(type: FailureType.unknown)` | Show localized generic login failure message via `BlocErrorListener`. |

## Firebase Console Prerequisites

To run Google Sign-In on Web against the configured Firebase project (`moneta-b40ec`):

1. Enable **Google** as a sign-in provider in Firebase Console → Authentication → Sign-in method.
2. Ensure the local development domain (`localhost` / `127.0.0.1`) and any deployed web domain are listed under Authentication → Settings → Authorized domains.
