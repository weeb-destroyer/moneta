import 'dart:async';

import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared/shared.dart';
import 'package:test/test.dart';

void main() {
  late _RecordingErrorLoggingService errorLogger;
  late _TestRepository repository;

  setUp(() {
    errorLogger = _RecordingErrorLoggingService();
    Logger.init(errorService: errorLogger);
    repository = _TestRepository();
  });

  tearDown(Logger.init);

  test('safeCall logs caught errors with repository tag and stack trace', () async {
    final exception = StateError('boom');

    final result = await repository.runAsync(() async => throw exception).run();

    expect(result.isLeft(), isTrue);
    final entry = await errorLogger.firstEntry;
    expect(entry.tag, '_TestRepository');
    expect(entry.message, contains('TEST_FAILURE'));
    expect(entry.error, same(exception));
    expect(entry.stackTrace, isNotNull);
  });

  test('safeCallSync logs caught errors with repository tag and stack trace', () async {
    final exception = StateError('sync boom');

    final result = repository.runSync(() => throw exception);

    expect(result.isLeft(), isTrue);
    final entry = await errorLogger.firstEntry;
    expect(entry.tag, '_TestRepository');
    expect(entry.message, contains('TEST_FAILURE'));
    expect(entry.error, same(exception));
    expect(entry.stackTrace, isNotNull);
  });

  test('safeStream logs stream errors with repository tag and stack trace', () async {
    final exception = StateError('stream boom');
    final controller = StreamController<int>();
    addTearDown(controller.close);

    final eventsFuture = repository.runStream(controller.stream).take(1).toList();
    controller.addError(exception, StackTrace.current);
    final events = await eventsFuture;

    expect(events.single.isLeft(), isTrue);
    final entry = await errorLogger.firstEntry;
    expect(entry.tag, '_TestRepository');
    expect(entry.message, contains('TEST_FAILURE'));
    expect(entry.error, same(exception));
    expect(entry.stackTrace, isNotNull);
  });
}

final class _TestFailure extends BaseFailure {
  const _TestFailure({super.debugMessage}) : super('TEST_FAILURE');
}

final class _TestRepository extends BaseRepository<_TestFailure> {
  TaskEither<_TestFailure, int> runAsync(Future<int> Function() action) => safeCall(action);

  Either<_TestFailure, int> runSync(int Function() action) => safeCallSync(action);

  Stream<Either<_TestFailure, int>> runStream(Stream<int> source) => safeStream(source);

  @override
  _TestFailure provideDefaultFailure(Object error) => _TestFailure(debugMessage: error.toString());
}

final class _RecordingErrorLoggingService extends ErrorLoggingService {
  final _completer = Completer<({String message, String? tag, Object? error, StackTrace? stackTrace})>();

  Future<({String message, String? tag, Object? error, StackTrace? stackTrace})> get firstEntry => _completer.future;

  @override
  Future<void> log(String message, {String? tag, Object? error, StackTrace? stackTrace}) async {
    if (!_completer.isCompleted) {
      _completer.complete((message: message, tag: tag, error: error, stackTrace: stackTrace));
    }
  }
}
