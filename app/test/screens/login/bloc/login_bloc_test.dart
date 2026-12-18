import 'dart:async';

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

  for (final failure in [
    const SessionPopupBlockedFailure(),
    const SessionUserDisabledFailure(),
    const SessionAccountExistsWithDifferentCredentialFailure(),
  ]) {
    blocTest<LoginBloc, LoginState>(
      'maps ${failure.code} and clears stale error on retry',
      build: () => LoginBloc(_loginRepository(TaskEither.left(failure))),
      act: (bloc) async {
        final failed = bloc.stream.firstWhere((state) => state.isFailure);
        bloc.add(const LoginEvent.googleSignInRequested());
        await failed;
        bloc.add(const LoginEvent.googleSignInRequested());
      },
      expect: () => [
        LoginState(status: AppStatus.loading),
        LoginState(
          status: AppStatus.failure,
          error: AppError(FailureType.custom, code: failure.code),
        ),
        LoginState(status: AppStatus.loading),
        LoginState(
          status: AppStatus.failure,
          error: AppError(FailureType.custom, code: failure.code),
        ),
      ],
    );
  }

  blocTest<LoginBloc, LoginState>(
    'returns to initial state without error when Google sign-in is cancelled',
    build: () => LoginBloc(_loginRepository(TaskEither.left(const SessionSignInCancelledFailure()))),
    act: (bloc) => bloc.add(const LoginEvent.googleSignInRequested()),
    expect: () => [LoginState(status: AppStatus.loading), LoginState()],
  );

  blocTest<LoginBloc, LoginState>(
    'emits generic failure for an unknown session failure',
    build: () => LoginBloc(_loginRepository(TaskEither.left(const SessionDefaultFailure()))),
    act: (bloc) => bloc.add(const LoginEvent.googleSignInRequested()),
    expect: () => [
      LoginState(status: AppStatus.loading),
      LoginState(status: AppStatus.failure, error: const AppError(FailureType.unknown)),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'emits a network UI error for a network session failure',
    build: () => LoginBloc(_loginRepository(TaskEither.left(const SessionDefaultFailure(type: FailureType.network)))),
    act: (bloc) => bloc.add(const LoginEvent.googleSignInRequested()),
    expect: () => [
      LoginState(status: AppStatus.loading),
      LoginState(status: AppStatus.failure, error: const AppError(FailureType.network)),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'emits success when Google sign-in completes',
    build: () => LoginBloc(_loginRepository(TaskEither.right(const Session(userId: 'uid-123')))),
    act: (bloc) => bloc.add(const LoginEvent.googleSignInRequested()),
    expect: () => [LoginState(status: AppStatus.loading), LoginState(status: AppStatus.success)],
  );

  blocTest<LoginBloc, LoginState>(
    'ignores duplicate sign-in requests while loading',
    build: () {
      final completer = Completer<Either<SessionFailure, Session>>();
      final repository = MockSessionRepository();
      when(repository.signInWithGoogle()).thenReturn(TaskEither(() => completer.future));
      final bloc = LoginBloc(repository);
      Future<void>.delayed(Duration.zero, () => completer.complete(right(const Session(userId: 'uid-123'))));
      return bloc;
    },
    act: (bloc) {
      bloc
        ..add(const LoginEvent.googleSignInRequested())
        ..add(const LoginEvent.googleSignInRequested());
    },
    expect: () => [LoginState(status: AppStatus.loading), LoginState(status: AppStatus.success)],
  );
}

/// Creates a fresh login dependency returning the scenario's explicit result.
MockSessionRepository _loginRepository(TaskEither<SessionFailure, Session> result) {
  final repository = MockSessionRepository();
  when(repository.signInWithGoogle()).thenReturn(result);
  return repository;
}
