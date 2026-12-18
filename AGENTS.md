# Repository Guidelines

## Project Structure & Module Organization

This repository is a Dart workspace with a Flutter application and layered packages:

- `app/`: Flutter Web UI, routing, localization, and dependency wiring.
  Feature code lives under `app/lib/screens/<feature>/`; shared UI constants are in `app/lib/layout/`.
- `domain/`: entities, repository contracts, failures, and use cases. This layer must not depend on Flutter or `data`.
- `data/`: API clients, secure-storage persistence, repository implementations, authentication, and generated API models.
- `dependency_injection/`: initializes the data and domain dependency graphs.
- `domain_shared/`: data structures shared across domain boundaries.
- `shared/`: cross-cutting utilities such as logging and extensions.

Place Dart tests in each package's `test/` directory and name them `*_test.dart`.

## Build, Test, and Development Commands

Use the Flutter/Dart versions declared in the root `pubspec.yaml` (Flutter 3.41.5, Dart 3.10.x).

```sh
flutter pub get
dart run build_runner build
flutter analyze
cd app && flutter run -d chrome
```

Run tests per package (`flutter test` in `app/` and `data/`; `dart test` in `domain/`, `shared/`, and `packages/app_lints/`); see `docs/DEVELOPMENT.md`.

Run code generation after changing AutoRoute pages, Freezed models, Injectable registrations, or serialized DTOs. 
Do not manually edit `*.g.dart`, `*.freezed.dart`, `*.config.dart`, or `app_router.gr.dart`.

## Coding Style & Naming Conventions

Follow `analysis_options.yaml` and format with `dart format --line-length=120`; the configured line width is 120. 
Use two-space indentation, single quotes, explicit return types, and `const` constructors where possible. 
Files use `snake_case.dart`, types use `UpperCamelCase`, and members use `lowerCamelCase`. 
Keep feature BLoCs beside their screens in `screens/<feature>/bloc/`.
Keep feature drafts, form/view models, selection results, and table-row models in the owning feature or flow's `models/` directory. Give them independent Dart libraries and import them directly instead of exposing them through a BLoC or widget library.
State files contain state declarations, state-specific status/operation enums, and values derived directly from state. Keep model parsing and validation on the model, state updates and orchestration in the BLoC, and business rules in domain.
See `docs/ARCHITECTURE.md` for presentation model placement and state responsibilities.
Preserve dependency direction strictly: UI widgets may only dispatch events to and render state from BLoCs; they must not invoke use cases or repositories directly. 
BLoCs may invoke domain repository contracts for simple operations and use cases for business logic.
Keep use cases for validation, transformation, or coordination across dependencies; avoid forwarding-only wrappers. The `data` layer implements domain repository contracts.

Keep names aligned across an entity and its data boundary by using the same domain noun. 
For example, use `Session`, `SessionRepository`, `SessionRepositoryImpl`, `SessionOrm`, `SessionManager`, `SessionDto`, and `SessionApiClient`;
Do not mix `Authentication*` and `Session*` names for these representations of the same concept.
Use cases may instead be named after the business operation they perform, such as `CheckInVisitUseCase` or `CalculateDistanceToLocationUseCase`.

Always add documentation for fields, functions, and methods. File-level documentation is optional.

For UI work, follow `docs/UI_GUIDELINES.md` and `app/lib/AGENTS.md`. Use `LucideIcons` from `lucide_icons_flutter` for interface icons. Use the shared `AppButton` for labeled actions, with `AppButtonVariant` for emphasis and `AppButtonTone` for semantic color. Keep standard button sizing in `AppSize.buttonHeight` (48 logical pixels).

## Error Handling

- Data layer catches technical exceptions and converts them into domain failures.
- Repository returns `Either`/`TaskEither` containing those failures.
- Use case may transform failures when the business operation needs different semantics.
- `BLoC` decides how failures affect UI state.
- BLoC states that represent asynchronous operations must implement `AppStatusMixin`, whose single contract exposes both `AppStatus status` and `AppError? error`.
- Before starting or retrying an asynchronous operation, the BLoC must emit `AppStatus.loading` and clear the previous presentation error. Map domain failures with `toAppError()` and emit `AppStatus.failure`; do not localize messages in the BLoC.
- Screens must handle presentation errors with `BlocErrorListener`, which reads `error` through `AppStatusMixin`. Use its default messages for cross-cutting failures such as network errors, and use `messageBuilder` only for feature-specific overrides. Do not duplicate this behavior with ad hoc failure snackbars in `BlocConsumer` or `BlocListener`.
- Keep success-only effects such as navigation in a separate listener whose `listenWhen` checks the status transition. Use `BlocErrorListener.onError` only for local UI recovery, such as allowing a failed value to be submitted again.

Avoid forwarding-only use cases. Avoid catching a failure merely to return the same failure.

## Code Review Guidelines

Every file review must include actionable suggestions for improvement. Clearly distinguish required fixes from optional recommendations, and provide suggestions even when no defects are found.

## Technical and Business Documentation

Whenever a code change affects technical design or business behavior, update the corresponding documentation in `docs/` in the same change so docs stay aligned with the implemented code:

- **Technical documentation (`docs/`):** Update relevant technical docs (such as `docs/ARCHITECTURE.md`, `docs/DATA_MAPPING.md`, `docs/DEVELOPMENT.md`, `docs/TESTING_MOCKS.md`, `docs/UI_GUIDELINES.md`, or add a new document under `docs/` when introducing a new convention or subsystem) whenever a change alters architecture, layering, state/model placement, data mapping, UI guidelines, testing patterns, build/dev workflows, or technical contracts.
- **Business documentation (`docs/business/`):** Update the corresponding business document in `docs/business/` whenever a change adds, modifies, or removes business rules, workflows, validation, API contracts, permissions, or user-facing feature behavior. If no business document exists yet for that feature or flow, create one under `docs/business/`.

## Testing Guidelines

Use `flutter_test` for widget tests and the Dart test runner for package-level unit tests. New behavior should include focused tests, especially for BLoC transitions, use cases, repository failures, and authentication/session routing. Run `flutter test` and `flutter analyze` before submitting.

For asynchronous BLoCs, test the `loading -> success` and `loading -> failure` transitions, failure-to-`AppError` mapping, and clearing stale errors on retry. Widget tests must verify that `BlocErrorListener` shows one localized message, including the shared network message where applicable.

Find button actions by a stable key or localized label within the owning sheet, dialog, or action area. A key on `AppButton` identifies the wrapper, not its internal Material button; do not cast it to `FilledButton` or `OutlinedButton`. Scope type-based finders when multiple `AppButton` instances can appear. Verify icon touch targets independently of the labeled-button height token.

## Commit & Pull Request Guidelines

Follow Conventional Commits using the `<type>(<scope>): <description>` format. Keep descriptions concise and imperative, for example `feat(session): add session-aware home routing`. Pull requests should describe the change, verification commands, and related issue; include screenshots or recordings for UI changes and call out generated files or configuration changes.

Use these commit types:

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

## Security & Configuration

Never commit credentials, access tokens, or local secure-storage contents. Supply environment-specific backend values through supported build-time configuration (for example `--dart-define=SUPABASE_URL=...` and `--dart-define=SUPABASE_ANON_KEY=...`) and avoid hard-coded production endpoints.
