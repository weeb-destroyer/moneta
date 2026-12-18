# Shared test mocks

The `app`, `data`, and `domain` packages have a `test/support/mock_setup.dart` file. It declares
`@GenerateNiceMocks`, exports the generated mocks, and registers dummy values for Mockito.
Tests can use these mocks without redeclaring interfaces or importing mocks from another test.

## Usage

Import the setup file using a path relative to the current test and call `setUpAll(setUpTestMocks)`.

App BLoCs receive domain repository mocks directly for simple operations. Stub and verify
repository methods using their current arguments instead of constructing forwarding-only
use cases. Domain tests cover retained business use cases.

- Create fresh instances in `setUp` or inside each test; avoid mock singletons.
- Dummy values let Mockito handle `when`, argument matching, and `verify` for complex return types.
  They do not represent business results: always stub the operation being tested.
- `TaskEither` is a lazy value, so it can use `thenReturn(TaskEither.right(...))`.
  For `Future`, use `thenAnswer((_) async => ...)`; for `Stream`, use
  `thenAnswer((_) => Stream.fromIterable(...))`.
- Use `captureAny`/`captureAnyNamed` to check arguments. Capture once, then check
  the fields; `verify` marks matching invocations as verified.
- For retries, change the stubbed result and preserve assertions for `loading → success/failure`,
  `AppError` mapping, and clearing stale errors.

## BLoC tests

Use `blocTest` from `package:bloc_test/bloc_test.dart` for BLoC behavior tests in `app`.
Mockito supplies dependency mocks; `blocTest` subscribes before `act`, checks the complete
emitted state sequence, and closes the BLoC before running `verify` and its `tearDown`.

```dart
import 'package:app/base/base.dart';
import 'package:app/screens/login/bloc/login_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);
  late MockSessionRepository repository;

  setUp(() {
    repository = MockSessionRepository();
    when(repository.signInWithGoogle()).thenReturn(
      TaskEither.right(const Session(userId: 'uid-1', email: 'user@example.com')),
    );
  });

  blocTest<LoginBloc, LoginState>(
    'authenticates with Google and emits success state',
    build: () => LoginBloc(repository),
    act: (bloc) => bloc.add(const LoginEvent.googleSignInRequested()),
    expect: () => [
      LoginState(status: AppStatus.loading),
      LoginState(status: AppStatus.success),
    ],
    verify: (_) {
      verify(repository.signInWithGoogle()).called(1);
    },
  );
}
```

- Create dependencies in `setUp` or `build`, keeping each scenario isolated. Pass every
  stubbed repository into the BLoC constructor, including optional dependencies. Keep real
  retained business use cases where the test exercises them alongside the BLoC.
- Put final dependency and side-effect checks in `verify`. Assertions about an operation
  while it is pending belong in `act`.
- For multi-step scenarios, subscribe to completion conditions before dispatching events
  or completing a `Completer`. Await those conditions before changing stubs or sending the next event.
  Search/filter events may first emit the previous success state with updated filters;
  wait through loading before accepting the next success.
- Include initialization, intermediate edits, failures, and retries in `expect`; avoid
  `skip` or fixed delays that hide transitions. Use `expect: () => []` when no state is emitted.
- Use `seed` only when the initial state is a prerequisite rather than behavior under test.
- Let `blocTest` close the BLoC. Complete pending operations in `act`, and close test-owned
  controllers, remove listeners, and reset `getIt` in teardown. Widget tests retain their own lifecycle.

## Helpers

- `app/test/support/fake_settings_repository.dart` provides `FakeSettingsRepository` and `pumpWithLanguage`
  for widget tests that exercise `SettingsBloc`, language switching, and storage failure feedback.
- `app/test/support/mock_setup.dart`, `data/test/support/mock_setup.dart`, and `domain/test/support/mock_setup.dart`
  centralize generated Mockito mocks and dummy registrations for each package.
- Screen-specific fixtures remain alongside their tests. Tests own their completers and stream controllers
  and must complete or close them in teardown.

## Adding and regenerating mocks

1. Add the import and `MockSpec<Dependency>()` to the setup file of the package that uses it.
2. For a generic type without a registered dummy, register the exact type with `provideDummyBuilder`.
   Use a builder that creates fresh values rather than retaining test instances in the registry.
3. Run the following command in the changed package:

```sh
dart run build_runner build
```

Run `dart run build_runner build` in each affected package (`domain`, `data`, `app`).
Use a full build: a narrow output filter can remove other generated outputs from the package.
Do not manually edit `.mocks.dart`, `.freezed.dart`, or `.g.dart` files.

Validate with `dart test` in `domain`/`shared`, `flutter test` in `app`/`data`,
`flutter analyze` in `app`/`data`, and `dart analyze` in `domain`.
