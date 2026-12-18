import 'dart:async';

import 'package:app/base/base.dart';
import 'package:app/di/injection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GlobalLoadingController controller;
  late _TestBloc bloc;

  setUp(() async {
    await getIt.reset();
    getIt.registerSingleton<GlobalLoadingController>(GlobalLoadingController());
    controller = getIt<GlobalLoadingController>();
    bloc = _TestBloc();
  });

  tearDown(() async {
    await bloc.close();
    controller.dispose();
  });

  test('tracks the owning BLoC and event runtime types', () async {
    final operation = Completer<int>();
    final result = Completer<int>();

    bloc.add(_Run(operation.future, result));
    await _flushEvents();

    expect(controller.isLoading, isTrue);
    expect(controller.activeEventTags, {'_TestBloc/_Run': 1});

    operation.complete(42);
    expect(await result.future, 42);
    expect(controller.isLoading, isFalse);
    expect(controller.activeEventTags, isEmpty);
  });

  test('returns an immutable snapshot of active tags', () async {
    final operation = Completer<int>();
    bloc.add(_Run(operation.future, Completer<int>()));
    await _flushEvents();

    final snapshot = controller.activeEventTags;
    expect(() => snapshot['_TestBloc/_Run'] = 2, throwsUnsupportedError);

    operation.complete(1);
    await _flushEvents();
    expect(snapshot, {'_TestBloc/_Run': 1});
    expect(controller.activeEventTags, isEmpty);
  });

  test('reference-counts matching events and tracks other event types independently', () async {
    final first = Completer<int>();
    final second = Completer<int>();
    final other = Completer<void>();
    bloc
      ..add(_Run(first.future, Completer<int>()))
      ..add(_Run(second.future, Completer<int>()))
      ..add(_RunOther(other.future));
    await _flushEvents();

    expect(controller.activeEventTags, {'_TestBloc/_Run': 2, '_TestBloc/_RunOther': 1});

    first.complete(1);
    await _flushEvents();
    expect(controller.activeEventTags, {'_TestBloc/_Run': 1, '_TestBloc/_RunOther': 1});

    second.complete(2);
    await _flushEvents();
    expect(controller.isLoading, isTrue);
    expect(controller.activeEventTags, {'_TestBloc/_RunOther': 1});

    other.complete();
    await _flushEvents();
    expect(controller.isLoading, isFalse);
  });

  test('preserves errors and releases the event tag', () async {
    final operation = Completer<int>();
    final result = Completer<int>();
    final error = StateError('failed');
    bloc.add(_Run(operation.future, result));
    await _flushEvents();

    operation.completeError(error);

    await expectLater(result.future, throwsA(same(error)));
    expect(controller.isLoading, isFalse);
    expect(controller.activeEventTags, isEmpty);
  });
}

Future<void> _flushEvents() => Future<void>.delayed(Duration.zero);

sealed class _TestEvent {}

final class _Run extends _TestEvent {
  _Run(this.operation, this.result);

  final Future<int> operation;
  final Completer<int> result;
}

final class _RunOther extends _TestEvent {
  _RunOther(this.operation);

  final Future<void> operation;
}

final class _TestBloc extends Bloc<_TestEvent, void> with GlobalLoadingBlocMixin<_TestEvent, void> {
  _TestBloc() : super(null) {
    on<_Run>((event, emit) async {
      try {
        event.result.complete(await trackGlobalLoading(event, () => event.operation));
      } catch (error, stackTrace) {
        event.result.completeError(error, stackTrace);
      }
    });
    on<_RunOther>((event, emit) => trackGlobalLoading(event, () => event.operation));
  }
}
