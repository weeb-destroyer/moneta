# Development and verification

## Setup

The root `pubspec.yaml` declares Flutter 3.41.5 and Dart `^3.10.7`. Install the matching Flutter toolchain and a modern web browser (Chrome or Edge) for Flutter Web development.

From the repository root:

```sh
flutter --version
flutter doctor
flutter pub get
```

Run `dart run build_runner build` in each affected package (`domain`, `data`, `app`) after changing AutoRoute routes, Freezed/JSON models, or Injectable registrations. Localization sources are in `app/lib/l10n/arb/`; run `flutter gen-l10n` from `app/` after editing them.

## Runtime configuration

`SUPABASE_URL` and `SUPABASE_ANON_KEY` are optional at startup: Firebase Auth and local storage initialize without them, and a `StateError` is only thrown when a Supabase-backed remote client resolves `SupabaseClient`. When connecting to Supabase, supply both values at build/run time via `--dart-define`:

```sh
cd app
flutter run -d chrome --dart-define=SUPABASE_URL=https://example.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

| Setting | Source and behavior |
| --- | --- |
| `SUPABASE_URL` | Optional at startup; required when resolving `SupabaseClient`. Compile-time Supabase project URL: absolute HTTP(S) URL without credentials, query, or fragment; normalized at startup. |
| `SUPABASE_ANON_KEY` | Optional at startup; required when resolving `SupabaseClient`. Compile-time Supabase anonymous/publishable key used to construct `SupabaseClient`. |

Supply deployment-specific values through local configuration or CI. Never commit credentials.

## Verification

From the root:

```sh
flutter analyze
```

Run each following command from the indicated directory. A root `flutter test` does not aggregate the workspace suites.

| Directory | Command |
| --- | --- |
| `app` | `flutter test` |
| `data` | `flutter test` |
| `domain` | `dart test` |
| `shared` | `dart test` |
| `packages/app_lints` | `dart pub get`, then `dart test` (separate package) |

To verify the Web bundle:

```sh
cd app
flutter build web --dart-define=SUPABASE_URL=https://example.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

## Web deployment (Firebase Hosting)

Firebase Hosting is configured in `app/firebase.json` and `app/.firebaserc` (project `moneta-b40ec`) to serve `app/build/web` with SPA rewrites to `/index.html` and `Cache-Control: no-cache` on Flutter bootstrap entrypoints.

From `app/`:

```sh
flutter clean
flutter pub get
flutter build web --release --dart-define=SUPABASE_URL=https://example.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
firebase deploy --only hosting
```

Run `flutter clean` before `flutter build web` whenever web plugins are added or updated so Flutter regenerates `web_plugin_registrant.dart` instead of reusing a stale cached registrant.

Ensure every production and custom domain (for example `https://moneta-b40ec.web.app/**` and `https://moneta-b40ec.firebaseapp.com/**`) is listed under **Supabase Dashboard -> Authentication -> URL Configuration -> Redirect URLs** so Google OAuth sign-in redirects back to the deployed origin.

The app and data suites make missed pointer hit-test warnings fatal through
`test/flutter_test_config.dart`. Target a hit-testable widget when tapping. Use
`warnIfMissed: false` only when the test intentionally taps a disabled or
otherwise non-interactive target and asserts that no action occurs.

Run `dart format --line-length=120 .` from the root when formatting changes are needed. Do not run generation or broad formatting solely to validate Markdown edits.

Cover BLoC loading/success/failure, clearing stale errors on retry, localized error presentation, repository DTO/failure mapping, and session routing. See [TESTING_MOCKS.md](TESTING_MOCKS.md) for fixtures and generation.

Browser verification is still needed for secure storage, CORS/TLS configuration, and end-to-end API behavior. Unit/widget suites alone cannot establish release readiness.
