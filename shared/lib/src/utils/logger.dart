import 'dart:developer' as dev;

/// The severity assigned to a log entry.
enum LogLevel {
  /// Diagnostic information intended for development and troubleshooting.
  debug,

  /// General information about normal application behavior.
  info,

  /// A recoverable or potentially problematic condition.
  warning,

  /// A failure that may include an error and stack trace.
  error,
}

/// A destination that receives structured application log entries.
sealed class LoggingService {
  /// Records [message] with its optional context.
  ///
  /// [Logger] catches failures from this method so logging destinations cannot
  /// interrupt application flow.
  Future<void> log(String message, {String? tag, Object? error, StackTrace? stackTrace});
}

/// A destination for [LogLevel.debug] entries.
abstract class DebugLoggingService extends LoggingService {}

/// A destination for [LogLevel.info] entries.
abstract class InfoLoggingService extends LoggingService {}

/// A destination for [LogLevel.warning] entries.
abstract class WarningLoggingService extends LoggingService {}

/// A destination for [LogLevel.error] entries.
abstract class ErrorLoggingService extends LoggingService {}

/// A process-wide logger with severity-specific optional destinations.
///
/// Every non-empty message is written to the configured console printer
/// (defaulting to `dart:developer.log`). Messages, errors, and stack traces
/// are not redacted, so callers must not include credentials or other
/// sensitive values.
class Logger {
  /// The destination for debug entries.
  static DebugLoggingService? _debugService;

  /// The destination for informational entries.
  static InfoLoggingService? _infoService;

  /// The destination for warning entries.
  static WarningLoggingService? _warningService;

  /// The destination for error entries.
  static ErrorLoggingService? _errorService;

  /// The console printer used for formatted log lines.
  static void Function(String message)? _printer = dev.log;

  /// Replaces the configured logging destinations and console [printer].
  ///
  /// An omitted destination is cleared rather than preserving its previous
  /// value. Passing `null` for [printer] disables console printing.
  static void init({
    DebugLoggingService? debugService,
    InfoLoggingService? infoService,
    WarningLoggingService? warningService,
    ErrorLoggingService? errorService,
    void Function(String message)? printer = dev.log,
  }) {
    _debugService = debugService;
    _infoService = infoService;
    _warningService = warningService;
    _errorService = errorService;
    _printer = printer;
  }

  static Future<void> _log(
    String message, {
    LogLevel level = LogLevel.info,
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) async {
    if (message.trim().isEmpty) {
      return;
    }

    final now = DateTime.now().toIso8601String();
    final tagStr = tag != null ? '[$tag]' : '';
    final levelStr = level.name.toUpperCase();

    final buffer = StringBuffer()
      ..write('[$now] ')
      ..write('[$levelStr] ')
      ..write(tagStr.isNotEmpty ? '$tagStr ' : '')
      ..write(message);

    if (error != null) buffer.write(' | Error: $error');
    if (stackTrace != null) buffer.write('\nStackTrace:\n$stackTrace');

    _printer?.call(buffer.toString());

    // Forward to service if available. Service failures should never crash app flow.
    try {
      switch (level) {
        case LogLevel.debug:
          await _debugService?.log(message, error: error, stackTrace: stackTrace, tag: tag);
        case LogLevel.info:
          await _infoService?.log(message, error: error, stackTrace: stackTrace, tag: tag);
        case LogLevel.warning:
          await _warningService?.log(message, error: error, stackTrace: stackTrace, tag: tag);
        case LogLevel.error:
          await _errorService?.log(message, error: error, stackTrace: stackTrace, tag: tag);
      }
      // ignore: avoid_catches_without_on_clauses
    } catch (serviceError, serviceStackTrace) {
      _printer?.call('[LOGGER_FAILURE] Failed to forward log to service | Error: $serviceError\n$serviceStackTrace');
    }
  }

  /// Starts writing a debug [msg].
  ///
  /// This fire-and-forget method does not wait for the debug destination.
  static void debug(String msg, {String? tag}) => _log(msg, level: LogLevel.debug, tag: tag);

  /// Starts writing an informational [msg].
  ///
  /// This fire-and-forget method does not wait for the information destination.
  static void info(String msg, {String? tag}) => _log(msg, level: LogLevel.info, tag: tag);

  /// Starts writing a warning [msg].
  ///
  /// This fire-and-forget method does not wait for the warning destination.
  static void warning(String msg, {String? tag}) => _log(msg, level: LogLevel.warning, tag: tag);

  /// Starts writing an error [msg] with optional failure context.
  ///
  /// This fire-and-forget method does not wait for the error destination.
  static void error(String msg, {String? tag, Object? error, StackTrace? stackTrace}) =>
      _log(msg, level: LogLevel.error, tag: tag, error: error, stackTrace: stackTrace);
}
