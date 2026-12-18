import 'dart:async';

import 'package:app/base/base.dart';
import 'package:app/di/injection.dart';
import 'package:app/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GlobalLoadingController controller;
  late _LoadingBloc bloc;

  setUp(() async {
    await getIt.reset();
    getIt.registerSingleton<GlobalLoadingController>(GlobalLoadingController());
    controller = getIt<GlobalLoadingController>();
    bloc = _LoadingBloc();
  });
  tearDown(() async {
    await bloc.close();
    controller.dispose();
  });

  testWidgets('shows the overlay only while global loading is active', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GlobalLoadingOverlay(controller: controller, child: const SizedBox()),
      ),
    );

    expect(find.byType(ModalBarrier), findsOneWidget);
    expect(find.byType(AppProgressIndicator), findsNothing);

    final operation = Completer<void>();
    bloc.add(_Load(operation.future));
    await tester.pump();

    expect(find.byType(ModalBarrier), findsNWidgets(2));
    expect(find.byType(AppProgressIndicator), findsOneWidget);

    operation.complete();
    await tester.pump();

    expect(find.byType(ModalBarrier), findsOneWidget);
    expect(find.byType(AppProgressIndicator), findsNothing);
  });

  testWidgets('blocks interaction and restores it after loading', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GlobalLoadingOverlay(
          controller: controller,
          child: Scaffold(
            body: TextButton(onPressed: () => taps++, child: const Text('Submit')),
          ),
        ),
      ),
    );

    final operation = Completer<void>();
    bloc.add(_Load(operation.future));
    await tester.pump();
    await tester.tap(find.text('Submit'), warnIfMissed: false);
    expect(taps, 0);

    operation.complete();
    await tester.pump();
    await tester.tap(find.text('Submit'));
    expect(taps, 1);
  });

  testWidgets('keeps feature loading independent from global loading', (tester) async {
    const localLoadingKey = Key('local-loading');
    await tester.pumpWidget(
      MaterialApp(
        home: GlobalLoadingOverlay(
          controller: controller,
          child: const Center(child: AppProgressIndicator(key: localLoadingKey)),
        ),
      ),
    );

    expect(find.byKey(localLoadingKey), findsOneWidget);
    expect(find.byType(ModalBarrier), findsOneWidget);

    final operation = Completer<void>();
    bloc.add(_Load(operation.future));
    await tester.pump();
    expect(find.byKey(localLoadingKey), findsOneWidget);
    expect(find.byType(ModalBarrier), findsNWidgets(2));

    operation.complete();
    await tester.pump();
    expect(find.byKey(localLoadingKey), findsOneWidget);
    expect(find.byType(ModalBarrier), findsOneWidget);
  });
}

final class _Load {
  const _Load(this.operation);

  final Future<void> operation;
}

final class _LoadingBloc extends Bloc<_Load, void> with GlobalLoadingBlocMixin<_Load, void> {
  _LoadingBloc() : super(null) {
    on<_Load>((event, emit) => trackGlobalLoading(event, () => event.operation));
  }
}
