import 'package:app/base/base.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows a localized floating snack bar for a network error', (tester) async {
    final cubit = _ErrorCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<_ErrorCubit>.value(
          value: cubit,
          child: const BlocErrorListener<_ErrorCubit, _ErrorState>(child: Scaffold(body: SizedBox.shrink())),
        ),
      ),
    );

    cubit.show(const AppError(FailureType.network));
    await tester.pump();

    expect(find.text('Network error. Check your connection and try again.'), findsOneWidget);
    expect(tester.widget<SnackBar>(find.byType(SnackBar)).behavior, SnackBarBehavior.floating);
  });

  testWidgets('does not notify twice when the selected error is unchanged', (tester) async {
    final cubit = _ErrorCubit();
    addTearDown(cubit.close);
    var notificationCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<_ErrorCubit>.value(
          value: cubit,
          child: BlocErrorListener<_ErrorCubit, _ErrorState>(
            onError: (_, _) => notificationCount++,
            child: const Scaffold(body: SizedBox.shrink()),
          ),
        ),
      ),
    );

    cubit.show(const AppError(FailureType.network));
    await tester.pump();
    cubit.show(const AppError(FailureType.network));
    await tester.pump();

    expect(notificationCount, 1);
  });

  testWidgets('uses the unknown message for an unhandled custom error', (tester) async {
    final cubit = _ErrorCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<_ErrorCubit>.value(
          value: cubit,
          child: const BlocErrorListener<_ErrorCubit, _ErrorState>(child: Scaffold(body: SizedBox.shrink())),
        ),
      ),
    );

    cubit.show(const AppError(FailureType.custom, code: 'UNHANDLED_CUSTOM_ERROR'));
    await tester.pump();

    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
  });

  testWidgets('can suppress a snack bar while still notifying the error callback', (tester) async {
    final cubit = _ErrorCubit();
    addTearDown(cubit.close);
    AppError? notifiedError;
    _ErrorState? notifiedState;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<_ErrorCubit>.value(
          value: cubit,
          child: BlocErrorListener<_ErrorCubit, _ErrorState>(
            onError: (error, state) {
              notifiedError = error;
              notifiedState = state;
            },
            shouldShowSnackBar: (_, _) => false,
            child: const Scaffold(body: SizedBox.shrink()),
          ),
        ),
      ),
    );

    const error = AppError(FailureType.custom, code: 'INLINE_ERROR');
    cubit.show(error);
    await tester.pump();

    expect(notifiedError, error);
    expect(notifiedState?.error, error);
    expect(find.byType(SnackBar), findsNothing);
  });
}

/// Test state that exposes the shared status and error contract.
final class _ErrorState with AppStatusMixin {
  /// Creates a state with the given presentation [error].
  const _ErrorState({this.error});

  @override
  AppStatus get status => AppStatus.initial;

  @override
  final AppError? error;
}

/// Test cubit that exposes presentation errors through [_ErrorState].
final class _ErrorCubit extends Cubit<_ErrorState> {
  /// Creates a cubit without an active error.
  _ErrorCubit() : super(const _ErrorState());

  /// Emits [error] for listener verification.
  void show(AppError error) => emit(_ErrorState(error: error));
}
