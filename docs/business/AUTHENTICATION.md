# Authentication (Supabase Auth)

## Overview

Moneta authenticates users through **Supabase Auth** using **Google OAuth 2.0**. Supabase Auth is the single source of truth for session persistence, startup restoration, token refresh, and sign-out across the application, and automatically attaches the authenticated JWT (`role: 'authenticated'`, `sub: <user uuid>`) to all Supabase PostgREST and RPC calls.

## Supported Sign-In Methods

- **Google OAuth** (`OAuthProvider.google`):
  - On Flutter Web, `GoTrueClient.signInWithOAuth` launches the Google account chooser (`prompt=select_account`) using `LaunchMode.platformDefault` and completes the PKCE callback automatically inside `Supabase.initialize`.
  - On non-web platforms, `signInWithOAuth` launches an external browser session (`LaunchMode.externalApplication`).
  - No passwords are stored or collected by Moneta.

## Session Lifecycle & Routing

1. **Startup**: `main.dart` initializes the DI graph via `DependencyInjection().init()`, which calls `Supabase.initialize` when `SUPABASE_URL` and `SUPABASE_ANON_KEY` are supplied through `--dart-define`.
2. **Observation**: `AppBloc` subscribes once to `SessionRepository.watchStatus()`, which maps `GoTrueClient.onAuthStateChange` to:
   - `SessionStatus.authenticated` when `AuthState.session != null`.
   - `SessionStatus.unauthenticated` when `AuthState.session == null`.
3. **Automatic Routing**:
   - `AppAuthStatus.authenticated` navigates to `HomeRoute` (`/home`), replacing the stack.
   - `AppAuthStatus.unauthenticated` (including after sign-out) navigates to `LoginRoute` (`/login`), replacing the stack.
   - `AppAuthStatus.sessionExpired` navigates to `LoginRoute` (`/login`) and displays the localized session-expired message.

## Account Summary & Sign-Out

- `HomeScreen` loads the active `Session` (`userId`, `displayName`, `email`, `photoUrl` derived from `User.userMetadata`) via `SessionRepository.getCurrent()`.
- Selecting **Sign out** calls `SessionRepository.revoke()`, which invokes `GoTrueClient.signOut()`.
- On successful sign-out, `onAuthStateChange` emits `AuthChangeEvent.signedOut` with a `null` session, causing `AppBloc` to route the user back to `LoginRoute`.
- If sign-out fails, the error is surfaced via `BlocErrorListener` and the user stays on `HomeScreen` to retry.

## Error Handling Rules

| Supabase Auth Error / Outcome | Domain Failure | UI Behavior |
| --- | --- | --- |
| `signInWithOAuth` returns `false` | `SessionSignInCancelledFailure` | Reset `LoginBloc` to idle (`AppStatus.initial`) without showing an error snackbar. |
| `AuthException(code: 'user_banned')` | `SessionUserDisabledFailure` | Show localized disabled-account error via `BlocErrorListener`. |
| `AuthException(code: 'identity_already_exists' \| 'email_exists')` | `SessionAccountExistsWithDifferentCredentialFailure` | Show localized provider-conflict error via `BlocErrorListener`. |
| `AuthRetryableFetchException` | `SessionDefaultFailure(type: FailureType.network)` | Show shared localized network error message via `BlocErrorListener`. |
| Any other `AuthException` or unexpected error | `SessionDefaultFailure(type: FailureType.unknown)` | Show localized generic login failure message via `BlocErrorListener`. |

## Supabase & Google Cloud Prerequisites

1. Create a Web OAuth 2.0 Client ID in Google Cloud Console with Authorized Redirect URI `https://<project-ref>.supabase.co/auth/v1/callback`.
2. Enable **Google** under Supabase Dashboard → **Authentication → Sign In / Providers** and paste the Client ID and Client Secret.
3. Add your local development origin (for example `http://localhost:8080/**`) and deployed web URL under Supabase Dashboard → **Authentication → URL Configuration**.
