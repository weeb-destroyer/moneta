# Moneta

Moneta is a Flutter Web application built with Clean Architecture in a multi-package Dart workspace. It currently includes adaptive sign-in UI, session lifecycle management, user/account/settings data & domain layers, and persisted language & theme preferences.

## Documentation

- [Architecture and feature map](docs/ARCHITECTURE.md)
- [Data DTO mapping](docs/DATA_MAPPING.md)
- [Development, configuration, and verification](docs/DEVELOPMENT.md)
- [UI guidelines](docs/UI_GUIDELINES.md)
- [Shared test mocks](docs/TESTING_MOCKS.md)
- [Authentication business rules](docs/business/AUTHENTICATION.md)
- [Settings business rules](docs/business/SETTINGS.md)

## Technology stack

- Flutter 3.41.5 and Dart 3.10.x
- `flutter_bloc` for presentation state management
- `auto_route` for navigation
- `get_it` and `injectable` for dependency injection
- `firebase_auth` for Google Sign-In and session lifecycle management
- `supabase` for remote data access authenticated via Firebase Auth ID tokens
- `fpdart` (`Either` and `TaskEither`) for success and failure flows
- `freezed` and `json_serializable` for immutable models and serialization
- `flutter_secure_storage` for persisted device preferences and cached local data
- Dart workspaces for monorepo management

## Architecture

The main dependency flow is:

```text
Widget -> BLoC -> Repository contract <- Repository implementation -> API / local storage
             -> Use case -> Repository contract
```

- Widgets only dispatch events and render state from BLoCs.
- BLoCs invoke domain repository contracts for simple operations.
- Use cases coordinate validation, transformation, or multiple dependencies; avoid wrappers that only forward a repository call.
- `domain` defines entities, failures, use cases, and repository contracts without depending on Flutter or `data`.
- `data` implements repositories, communicates with APIs, manages secure storage, and maps exceptions to domain failures.

### Presentation status and errors

BLoC states for asynchronous operations use the shared `AppStatusMixin` contract, which exposes both `AppStatus status`
and `AppError? error`. A BLoC clears the previous error when an operation starts,
maps domain failures through `toAppError()`, and never constructs localized UI messages.

Screens wrap their content with `BlocErrorListener` to present failures. The listener supplies shared messages for
cross-cutting failures such as network errors. A screen may provide a `messageBuilder` for feature-specific errors,
while success effects such as navigation remain in a dedicated `BlocListener` or `BlocConsumer` listener. Avoid
showing a second failure snackbar from that success listener.

```dart
BlocErrorListener<FeatureBloc, FeatureState>(
  messageBuilder: (context, error, _) => switch (error.type) {
    FailureType.custom => context.l10n.feature_error_failed,
    FailureType.network || FailureType.unknown => null,
  },
  child: BlocConsumer<FeatureBloc, FeatureState>(
    listenWhen: (previous, current) => previous.status != current.status && current.isSuccess,
    listener: _handleSuccess,
    builder: _buildContent,
  ),
)
```

## Workspace structure

```text
app/                   Flutter Web UI, BLoCs, routing, localization, layout tokens, and shared widgets
data/                  Firebase Auth, Supabase remote clients, local storage, and repository implementations
dependency_injection/  Initialization of the data and domain dependency graphs
domain/                Entities, failures, repository contracts, and use cases
domain_shared/         Data types shared across domain boundaries
shared/                Shared logging, extensions, and utilities
```

Presentation code is organized by feature under `app/lib/screens/<feature>/`. Each feature's BLoC is located in its corresponding `bloc/` directory. Feature drafts, form/view models, selection results, and table-row models belong in the owning feature or flow's `models/` directory and are imported directly. State files contain state, state-specific status/operation enums, and values derived directly from state; model parsing belongs on models and state updates belong in BLoCs. See [presentation model and state ownership](docs/ARCHITECTURE.md#presentation-models-and-state-ownership) for examples.

Tests belong in each package's `test/` directory and use the `*_test.dart` suffix.

## Requirements

- Flutter 3.41.5
- Dart 3.10.7 or a compatible Dart 3.10.x release
- A modern web browser (Chrome or Edge) for Flutter Web development

Verify the local toolchain:

```sh
flutter doctor
flutter --version
```

## Installation and usage

Install workspace dependencies from the repository root:

```sh
flutter pub get
```

Run the application from the `app` package (supply `SUPABASE_URL` and `SUPABASE_ANON_KEY` when resolving Supabase-backed remote clients; Firebase Auth sign-in works even when omitted):

```sh
cd app
flutter run -d chrome --dart-define=SUPABASE_URL=https://example.supabase.co --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Do not commit credentials, API keys, tokens, or production endpoints to the repository.

## Startup and authentication flow

1. Startup registers app dependencies, initializes Firebase (`DefaultFirebaseOptions.currentPlatform`), and initializes the data and domain dependency graphs.
2. `AppRouter` opens on `LoginRoute` (`/login`) while `AppBloc` observes `SessionRepository.watchStatus()`, which maps `FirebaseAuth.authStateChanges()` into domain `SessionStatus`.
3. Authenticated sessions replace the stack with `HomeRoute` (`/home`); unauthenticated or expired sessions replace the stack with `LoginRoute` (`/login`).
4. An expired session also displays a localized expiration notification.
5. Sign-in uses Google Sign-In through Firebase Auth (`signInWithPopup` on Web with `prompt=select_account`, `signInWithProvider` on non-web platforms), and sign-out calls `FirebaseAuth.signOut()`.

Firebase Auth manages session persistence and restoration. `FlutterSecureStorage` persists device preferences (`app_language`, `app_appearance`) and cached user profile data. See [docs/business/AUTHENTICATION.md](docs/business/AUTHENTICATION.md) for the full contract and error mapping.

## Code generation

Run code generation in each affected package (`domain`, `data`, `app`) after changing AutoRoute routes, Freezed or JSON models, or Injectable registrations:

```sh
dart run build_runner build
```

Do not manually edit generated files such as `*.g.dart`, `*.freezed.dart`, `*.config.dart`, or `app_router.gr.dart`.

## Localization

Translation sources are stored in `app/lib/l10n/arb/`. Regenerate localization files after updating the ARB files:

```sh
cd app
flutter gen-l10n
```

## Quality checks

Run formatting and analysis from the repository root:

```sh
dart format --line-length=120 .
flutter analyze
```

Run tests in each package; the root does not aggregate all package test directories. See
[verification commands](docs/DEVELOPMENT.md#verification).

Tests can also be run for an individual package during development:

```sh
cd domain
dart test
```

Prioritize tests for BLoC transitions, use cases, repository failure mapping, session routing, and persistence.
For asynchronous presentation flows, cover `loading -> success`, `loading -> failure`, stale-error clearing on retry,
and a widget test proving that `BlocErrorListener` displays exactly one localized error message.

## Git branching strategy

The repository uses the following long-lived and supporting branches:

```text
main
development
feature/*
fix/*
refactor/*
release/*
hotfix/*
```

- Create `feature/*` branches from `development` and merge them back into `development` through pull requests.
- Create `fix/*` branches from `development` for non-emergency bug fixes and merge them back into `development` through pull requests.
- Create `refactor/*` branches from `development` for code restructuring without behavior changes and merge them back into `development` through pull requests.
- Create a `release/*` branch only when QA/UAT begins or when preparing a store submission.
- Do not create separate branches for individual environments. Supply environment-specific values through `--dart-define` (for example `--dart-define=SUPABASE_URL=...` and `--dart-define=SUPABASE_ANON_KEY=...`).
- Create every `hotfix/*` branch from `main`.
- Use `hotfix/*` for urgent production fixes; use `fix/*` for routine bug fixes during development.
- Merge bug fixes into every active branch affected by the bug.

A `release/*` branch may contain only:

- Bug fixes.
- Version or build-number adjustments.
- Release-note changes.
- Release configuration updates.

Do not add new features to a release branch. After approval, merge the release branch into both `main` and `development`, then create a version tag on `main`. Production artifacts must be built only from a tag on `main`.

## Contributing

- Follow the dependency flow and keep domain/data names aligned (`Session`, `SessionRepository`, `SessionRepositoryImpl`, `SessionDto`, and so on).
- Format code with a line width of 120 and never manually edit generated files.
- Follow [Conventional Commits](https://www.conventionalcommits.org/) using the `<type>(<scope>): <description>` format,
  for example `feat(session): add session-aware home routing`.
- Pull requests should describe the change, list verification commands, link related issues, and include screenshots or recordings for UI changes.

Use one of the following commit types:

| Type | Purpose |
| --- | --- |
| `feat` | Add a feature |
| `fix` | Fix a bug |
| `refactor` | Restructure code without changing behavior |
| `style` | Apply formatting or lint-only changes |
| `test` | Add or update tests |
| `docs` | Update documentation |
| `chore` | Update dependencies, configuration, or maintenance tasks |
| `perf` | Improve performance |
| `build` | Update build scripts, Gradle, CocoaPods, or other build tooling |
| `ci` | Update CI/CD pipelines |

See [AGENTS.md](AGENTS.md) for the complete development and review conventions.
