import 'dart:async';

import 'package:shared/shared.dart';
import 'package:test/test.dart';

void main() {
  tearDown(() {
    Logger.init();
  });

  test('routes each level to its configured destination', () async {
    final debug = _DebugRecorder();
    final info = _InfoRecorder();
    final warning = _WarningRecorder();
    final error = _ErrorRecorder();
    Logger.init(debugService: debug, infoService: info, warningService: warning, errorService: error);

    Logger.debug('debug', tag: 'DebugTag');
    Logger.info('info', tag: 'InfoTag');
    Logger.warning('warning', tag: 'WarningTag');
    Logger.error('error', tag: 'ErrorTag');

    expect(await debug.entry, const _LogEntry('debug', tag: 'DebugTag'));
    expect(await info.entry, const _LogEntry('info', tag: 'InfoTag'));
    expect(await warning.entry, const _LogEntry('warning', tag: 'WarningTag'));
    expect(await error.entry, const _LogEntry('error', tag: 'ErrorTag'));
  });

  test('forwards error and stack trace context', () async {
    final service = _ErrorRecorder();
    final error = StateError('Failed');
    final stackTrace = StackTrace.current;
    Logger.init(errorService: service);

    Logger.error('request failed', tag: 'Network', error: error, stackTrace: stackTrace);

    expect(await service.entry, _LogEntry('request failed', tag: 'Network', error: error, stackTrace: stackTrace));
  });

  test('ignores empty and whitespace-only messages', () async {
    final service = _InfoRecorder();
    Logger.init(infoService: service);

    Logger.info('');
    Logger.info('   ');
    await Future<void>.delayed(Duration.zero);

    expect(service.wasCalled, isFalse);
  });

  test('initialization clears omitted destinations', () async {
    final service = _InfoRecorder();
    Logger.init(infoService: service);
    Logger.init();

    Logger.info('not forwarded');
    await Future<void>.delayed(Duration.zero);

    expect(service.wasCalled, isFalse);
  });

  test('swallows destination failures', () async {
    final service = _FailingErrorService();
    Logger.init(errorService: service);

    Logger.error('failure');
    await service.called;
    await Future<void>.delayed(Duration.zero);

    expect(service.wasCalled, isTrue);
  });

  test('writes formatted entries to a custom printer', () {
    final lines = <String>[];
    Logger.init(printer: lines.add);

    Logger.error('login failed', tag: 'SessionRepository', error: StateError('CONFIGURATION_NOT_FOUND'));

    expect(lines, hasLength(1));
    expect(lines.single, contains('[ERROR] [SessionRepository] login failed'));
    expect(lines.single, contains('CONFIGURATION_NOT_FOUND'));
  });
}

final class _LogEntry {
  const _LogEntry(this.message, {this.tag, this.error, this.stackTrace});

  final String message;
  final String? tag;
  final Object? error;
  final StackTrace? stackTrace;

  @override
  bool operator ==(Object other) =>
      other is _LogEntry &&
      other.message == message &&
      other.tag == tag &&
      identical(other.error, error) &&
      identical(other.stackTrace, stackTrace);

  @override
  int get hashCode => Object.hash(message, tag, error, stackTrace);
}

base mixin _Recorder {
  final Completer<_LogEntry> _entry = Completer<_LogEntry>();

  Future<_LogEntry> get entry => _entry.future;
  bool get wasCalled => _entry.isCompleted;

  Future<void> record(String message, {String? tag, Object? error, StackTrace? stackTrace}) async {
    _entry.complete(_LogEntry(message, tag: tag, error: error, stackTrace: stackTrace));
  }
}

final class _DebugRecorder extends DebugLoggingService with _Recorder {
  @override
  Future<void> log(String message, {String? tag, Object? error, StackTrace? stackTrace}) =>
      record(message, tag: tag, error: error, stackTrace: stackTrace);
}

final class _InfoRecorder extends InfoLoggingService with _Recorder {
  @override
  Future<void> log(String message, {String? tag, Object? error, StackTrace? stackTrace}) =>
      record(message, tag: tag, error: error, stackTrace: stackTrace);
}

final class _WarningRecorder extends WarningLoggingService with _Recorder {
  @override
  Future<void> log(String message, {String? tag, Object? error, StackTrace? stackTrace}) =>
      record(message, tag: tag, error: error, stackTrace: stackTrace);
}

final class _ErrorRecorder extends ErrorLoggingService with _Recorder {
  @override
  Future<void> log(String message, {String? tag, Object? error, StackTrace? stackTrace}) =>
      record(message, tag: tag, error: error, stackTrace: stackTrace);
}

final class _FailingErrorService extends ErrorLoggingService {
  final Completer<void> _called = Completer<void>();

  Future<void> get called => _called.future;
  bool get wasCalled => _called.isCompleted;

  @override
  Future<void> log(String message, {String? tag, Object? error, StackTrace? stackTrace}) async {
    _called.complete();
    throw StateError('Destination failed');
  }
}
