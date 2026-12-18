import 'dart:async';

import 'package:app/app/bloc/app_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  blocTest<AppBloc, AppState>(
    'maps authenticated, unauthenticated, and expired session statuses',
    build: () {
      final controller = StreamController<Either<SessionFailure, SessionStatus>>();
      final repository = MockSessionRepository();
      when(repository.watchStatus()).thenAnswer((_) => controller.stream);
      addTearDown(controller.close);
      final bloc = AppBloc(repository);
      Future<void>.delayed(Duration.zero, () {
        controller
          ..add(right(SessionStatus.authenticated))
          ..add(right(SessionStatus.unauthenticated))
          ..add(right(SessionStatus.expired));
      });
      return bloc;
    },
    act: (bloc) => bloc.add(const AppEvent.started()),
    wait: const Duration(milliseconds: 20),
    expect: () => [
      const AppState(authStatus: AppAuthStatus.authenticated),
      const AppState(authStatus: AppAuthStatus.unauthenticated),
      const AppState(authStatus: AppAuthStatus.sessionExpired),
    ],
  );
}
