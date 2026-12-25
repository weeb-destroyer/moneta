# Architecture and feature map

## Package responsibilities

| Package | Responsibility |
| --- | --- |
| `app` | Flutter Web UI screens, feature BLoCs, presentation errors, localization, routing, layout tokens, shared widgets |
| `domain` | Entities, repository contracts, failures, business use cases; no Flutter/data dependency |
| `data` | Request/response DTOs, API clients, Firebase Auth and repository implementations, secure storage persistence |
| `dependency_injection` | Initializes Data, then Domain; app registrations live in `app/lib/di/` |
| `domain_shared` | Shared domain types, including `SessionStatus`, `Language`, and `AppAppearance` |
| `shared` | Logging, extensions, synchronization utilities |
| `packages/app_lints` | Local analyzer plugin, configured by root `analysis_options.yaml`; outside the six workspace members |

Widgets dispatch BLoC events and render state. BLoCs call domain repositories for simple operations and use cases for business validation or coordination. Data repositories translate domain inputs to DTOs and technical exceptions to domain failures using the shared `safeCall` mechanism. API clients own HTTP and serialization boundaries.

## Feature and module map

DTO conversion is invoked by repositories, including pagination/filter mapping and domain ID unwrapping. Clients accept DTOs or primitives and handle HTTP serialization only. See [DATA_MAPPING.md](DATA_MAPPING.md) and the review checklist in [data/AGENTS.md](../data/AGENTS.md).

### App shell and screens (`app/lib/`)

| Area | Location and scope |
| --- | --- |
| Application shell | `app/` (`App`, `AppBloc`, `AppBlocObserver`) |
| Preferences | `app/settings/` (`SettingsBloc`, `showLanguagePicker`) |
| Authentication | `screens/login/` (`LoginScreen`, `LoginBloc`, showcase/sign-in/top-bar widgets) |
| Home | `screens/home/` (`HomeScreen`, `HomeBloc`, sidebar navigation, top bar with quick create-transaction action, and sign-out) |
| Ledger | `screens/ledger/` (`LedgerView`, `LedgerBloc`, monthly transaction list defaulting to the current month, and `showTransactionFormDialog`) |
| Reminders | `screens/reminders/` (`RemindersView`, `RemindersBloc`, timeline-grouped event reminders linked optionally to expenses, and `showReminderFormDialog`) |
| Workspace settings | `screens/workspace_settings/` (`WorkspaceSettingsView`, `WorkspaceSettingsBloc`, ledgers, categories, and wallets management) |
| Shared UI | `widgets/` (`AppAdaptiveLayout`, `AppButton`, `AppProgressIndicator`, `GlobalLoadingOverlay`) |
| Layout tokens | `layout/` (`AppBreakpoint`, `AppWindowSize`, `AppInsets`, `AppGaps`, `AppGapSize`, `AppCorner`, `AppSize`, `AppContentWidth`, `FinancialColors`, `MonetaColors`, `AppFontFamily`, `theme.dart`) |

### Domain and data modules (`domain/lib/src/entities/`, `data/lib/src/`)

| Domain noun | Scope |
| --- | --- |
| `session` | Firebase Auth Google sign-in, current session snapshot, sign-out, and auth-state lifecycle stream |
| `user` | Current user profile and local cache |
| `settings` | Persisted language and appearance preferences |
| `ledger` | Personal ledgers, bootstrap, create, update, duplicate, and delete |
| `wallet` | Active wallets and balances per ledger |
| `category` | Two-level expense/income categories per ledger |
| `transaction` | Monthly transaction listing and expense/income/transfer creation |
| `reminder` | User-owned event reminders optionally linked 1-to-1 to expense transactions |

## Startup and session lifecycle

`app/lib/main.dart` registers app dependencies, initializes Firebase and the data/domain graphs, installs error handlers, and starts `App`. `Data.init()` registers Firebase Auth and local storage without requiring Supabase credentials; when `SUPABASE_URL` and `SUPABASE_ANON_KEY` are provided, `DataModule` constructs the shared `SupabaseClient` authenticated via Firebase Auth ID tokens.

`AppBloc` observes `SessionRepository.watchStatus()` once and coordinates authentication routing. `SessionRepositoryImpl` maps `FirebaseAuth.authStateChanges()` into `SessionStatus.authenticated` / `SessionStatus.unauthenticated`. `AppState.authStatus` routes authenticated users to `HomeRoute` (`/home`) and unauthenticated or expired sessions to `LoginRoute` (`/login`).

Sign-out calls `FirebaseAuth.signOut()` through `SessionRepository.revoke()`. Firebase Auth updates `authStateChanges()`, which triggers navigation back to `LoginRoute`. See [docs/business/AUTHENTICATION.md](business/AUTHENTICATION.md) for the full authentication contract and error mapping.

## Dependency injection and factories

Resolve BLoCs through the registered DI factory in `BlocProvider.create`; do not construct BLoCs or use cases directly in widgets or route wrappers. The factory injects repository contracts and use cases through the BLoC constructor. Register use cases in the domain DI graph and BLoCs in the app DI graph.

Pass runtime route values through `getIt` factory parameters matching the constructor's `@factoryParam` order:

```dart
BlocProvider(
  create: (_) => getIt<FeatureDetailBloc>(param1: itemId),
  child: this,
)
```

Keep draft-scoped dependencies registered as factories so each new flow instance receives clean state. `BlocProvider.create` owns and closes the resolved BLoC; child routes sharing an existing flow consume that flow's BLoC.

After changing registrations or factory parameters, run `dart run build_runner build` in each affected package. Never edit generated DI configuration manually. Tests may construct BLoCs and use cases directly with controlled dependencies.

## Navigation and presentation

`app/lib/navigation/app_router.dart` defines AutoRoute routes (`/login` via `LoginRoute` and `/home` via `HomeRoute`). For multi-step flows, use nested routes where shared-flow BLoCs belong to wrapper routes and child screens consume the same instance.

Asynchronous feature states expose `AppStatus` and `AppError` through `AppStatusMixin`. Starting an operation clears stale errors. BLoCs map failures with `toAppError()`; `BlocErrorListener` localizes and displays them. Keep success effects such as navigation in a separate transition-filtered listener. Application authentication status is handled separately by `AppBloc`.

When synchronizing a form field's `TextEditingController` from BLoC state, loaded data, or picker results, use `controller.setTextIfChanged(value)` from `app/lib/extensions/extensions.dart` and avoid mutating controllers inside `build`.

For adaptive screens across mobile, tablet, and desktop viewports, use `AppAdaptiveLayout` (or `AppAdaptiveLayout.builder`) with `AppWindowSize` and Material 3 `AppBreakpoint` thresholds (`medium`: 600px, `expanded`: 840px).

## Paginated list contract

Feature list BLoCs that support search, filtering, refresh, and pagination should follow a consistent contract using Freezed events and `PaginatedItems` (`app/lib/models/paginated_items.dart`):

- `started(...)`, `searchChanged(query)`, and `filtersChanged(...)` start a new result set. Trim search terms and skip duplicate queries.
- `refreshed()` reloads page zero with current criteria, retaining existing items and pagination metadata until success. Ignore duplicate refresh, load-more, and retry events while a request is loading; search and filter changes may supersede an active request.
- `loadMore()` requires a successful current result set with remaining records. Advance the private next-page cursor only on success, and stop pagination when a server page returns no items.
- `retried()` repeats the failed page, including page zero after a failed refresh. Screens must not infer the failed page from item count.
- Track a request generation counter for first-page cycles so stale responses cannot overwrite newer criteria.
- Every request clears the presentation error when entering `AppStatus.loading`; failures map through `toAppError()`, retain existing items, and await explicit retry.

## Presentation models and state ownership

Every BLoC uses Freezed events and states, including `AppBloc` in `app/lib/app/bloc/` and `SettingsBloc` in `app/lib/app/settings/bloc/`. The `<name>_bloc.dart` library declares three parts: `<name>_event.dart`, `<name>_state.dart`, and generated `<name>_bloc.freezed.dart`. Event and state files declare `part of '<name>_bloc.dart';`. Keep event factory constructors and state declarations in their respective files, and regenerate Freezed output after changes. Enum events and handwritten state classes are not alternatives to this structure.

Feature-local presentation models live in `models/` under the feature or nested flow that owns them. This includes editable drafts, form/view models, picker selection results, and table-row values. Keep models shared by steps at their common flow level; keep step-specific models beside that step's `bloc/`.

```text
screens/<feature>/create/
  bloc/
    <feature>_create_bloc.dart
    <feature>_create_event.dart
    <feature>_create_state.dart
  models/
    models.dart
    <feature>_draft.dart
  <nested_step>/
    models/
      <step>_selection.dart
```

Generated Freezed files are omitted from this example. Each model is an independent Dart library with its own generated `part` when needed. Consumers import a model directly or through the local `models.dart` barrel; BLoC and screen libraries do not act as model exports.

| Owner | Responsibility |
| --- | --- |
| Presentation model | Editable input and display values; parsing, presentation validation, and formatting derived from its own fields |
| BLoC state | Data the UI renders or reacts to, state-specific status/operation enums, and read-only values or queries derived directly from state |
| BLoC | Event handling, state-update helpers, asynchronous orchestration, and private workflow data |
| Domain | Business validation, transformations, and coordination independent of presentation |
| Widget | Rendering, form-field feedback, controller lifecycle, and event dispatch |

A state may hold drafts and aggregate their values (for example checking required state fields and `items.every((item) => item.isValid)`). Do not declare draft classes or standalone model parsing helpers inside a state file. Helpers that construct updated state belong in the BLoC.

State-specific operation enums may remain with the state. This convention does not move domain entities into the app layer or turn presentation models into repository dependencies.

## Change checklist

- Keep repository contracts in domain and HTTP/DTO conversion in data.
- Keep screen state reactive and workflow-only values private to the BLoC.
- Put feature presentation models in the owning `models/` directory; keep state files focused on state and its direct derived values.
- When moving a model, update direct imports in widgets, BLoCs, routes, and tests, then regenerate its Freezed output and affected routes.
- Update ARB sources and generate localization when changing user-facing text.
- Regenerate affected models, routes, registrations, and mocks; never hand-edit generated output.
- Test business rules, failure mapping, retries, and routing at the layer that owns the behavior.
