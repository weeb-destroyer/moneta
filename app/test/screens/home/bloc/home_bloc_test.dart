import 'package:app/base/base.dart';
import 'package:app/screens/home/bloc/home_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  const activeSession = Session(userId: 'uid-123', email: 'alice@moneta.app', displayName: 'Alice Nguyen');

  blocTest<HomeBloc, HomeState>(
    'loads current session on started',
    build: () {
      final repository = MockSessionRepository();
      when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
      return HomeBloc(repository);
    },
    act: (bloc) => bloc.add(const HomeEvent.started()),
    expect: () => [
      const HomeState(status: AppStatus.loading, operation: HomeOperation.loadingSession),
      const HomeState(status: AppStatus.success, session: activeSession),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'maps session load failure and clears stale error on retry',
    build: () {
      final repository = MockSessionRepository();
      when(repository.getCurrent()).thenReturn(TaskEither.left(const SessionDefaultFailure(type: FailureType.network)));
      return HomeBloc(repository);
    },
    act: (bloc) async {
      final failed = bloc.stream.firstWhere((state) => state.isFailure);
      bloc.add(const HomeEvent.started());
      await failed;
      bloc.add(const HomeEvent.started());
    },
    expect: () => [
      const HomeState(status: AppStatus.loading, operation: HomeOperation.loadingSession),
      const HomeState(status: AppStatus.failure, error: AppError(FailureType.network)),
      const HomeState(status: AppStatus.loading, operation: HomeOperation.loadingSession),
      const HomeState(status: AppStatus.failure, error: AppError(FailureType.network)),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'clears session on successful sign out',
    build: () {
      final repository = MockSessionRepository();
      when(repository.revoke()).thenReturn(TaskEither.right(unit));
      return HomeBloc(repository);
    },
    seed: () => const HomeState(status: AppStatus.success, session: activeSession),
    act: (bloc) => bloc.add(const HomeEvent.signOutRequested()),
    expect: () => [
      const HomeState(status: AppStatus.loading, session: activeSession, operation: HomeOperation.signingOut),
      const HomeState(status: AppStatus.success),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'maps sign-out failure and clears stale error on retry',
    build: () {
      final repository = MockSessionRepository();
      when(repository.revoke()).thenReturn(TaskEither.left(const SessionDefaultFailure(type: FailureType.network)));
      return HomeBloc(repository);
    },
    seed: () => const HomeState(status: AppStatus.success, session: activeSession),
    act: (bloc) async {
      final failed = bloc.stream.firstWhere((state) => state.isFailure);
      bloc.add(const HomeEvent.signOutRequested());
      await failed;
      bloc.add(const HomeEvent.signOutRequested());
    },
    expect: () => [
      const HomeState(status: AppStatus.loading, session: activeSession, operation: HomeOperation.signingOut),
      const HomeState(status: AppStatus.failure, session: activeSession, error: AppError(FailureType.network)),
      const HomeState(status: AppStatus.loading, session: activeSession, operation: HomeOperation.signingOut),
      const HomeState(status: AppStatus.failure, session: activeSession, error: AppError(FailureType.network)),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'updates activeSection when sectionSelected is dispatched',
    build: () => HomeBloc(MockSessionRepository()),
    act: (bloc) {
      bloc
        ..add(const HomeEvent.sectionSelected(HomeSection.overview))
        ..add(const HomeEvent.sectionSelected(HomeSection.overview))
        ..add(const HomeEvent.sectionSelected(HomeSection.budgets));
    },
    expect: () => [
      const HomeState(activeSection: HomeSection.overview),
      const HomeState(activeSection: HomeSection.budgets),
    ],
  );
}
