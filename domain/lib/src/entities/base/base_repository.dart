import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

import 'base_failure.dart';

/// Base contract for repositories that expose failures of type [F].
///
/// Subclasses use the protected helpers to convert thrown objects and stream
/// errors into explicit `fpdart` results while logging their diagnostic details.
abstract class BaseRepository<F extends BaseFailure> {
  /// Maps an otherwise unhandled [error] to the repository's failure type.
  @protected
  F provideDefaultFailure(Object error);

  /// Wraps an asynchronous [action] in a lazy [TaskEither].
  ///
  /// A successful value is returned as `Right`. If [action] throws,
  /// the error is logged and mapped to an [F] and returned as `Left` using [onError], when supplied, or
  /// [provideDefaultFailure]. The action does not run until the returned task is executed.
  ///
  /// Use [onError] to map errors that have operation-specific meaning. It is
  /// called only after [action] throws and receives the original thrown object.
  ///
  /// For example:
  ///
  /// ```dart
  /// safeCall(
  ///   client.load,
  ///   onError: (error) => error is NotFoundException
  ///       ? const EntityNotFoundFailure()
  ///       : const EntityUnknownFailure(),
  /// );
  /// ```
  @protected
  TaskEither<F, T> safeCall<T>(Future<T> Function() action, {F Function(Object error)? onError}) {
    return TaskEither.tryCatch(
      () {
        return action();
      },
      (error, stack) {
        final failure = onError?.call(error) ?? provideDefaultFailure(error);
        _logFailure(failure, error, stack);
        return failure;
      },
    );
  }

  /// Executes a synchronous [action] and converts its outcome to [Either].
  ///
  /// A successful value is returned as `Right`. A thrown object is logged and mapped to an [F]
  /// and returned as `Left` using [onError], when supplied, or [provideDefaultFailure].
  ///
  /// Use [onError] to map errors that have operation-specific meaning. It is
  /// called only after [action] throws and receives the original thrown object.
  @protected
  Either<F, T> safeCallSync<T>(T Function() action, {F Function(Object error)? onError}) {
    try {
      return right(action());
      // ignore: avoid_catches_without_on_clauses
    } catch (error, stack) {
      final failure = onError?.call(error) ?? provideDefaultFailure(error);
      _logFailure(failure, error, stack);
      return left(failure);
    }
  }

  /// Converts values and errors from [source] into a stream of [Either] events.
  ///
  /// Each data event becomes `Right`. Each source error is logged and mapped to an [F]
  /// and emitted as `Left` using [onError], when supplied, or [provideDefaultFailure].
  ///
  /// Use [onError] to map errors that have operation-specific meaning.
  /// It is invoked separately for every error event emitted by [source].
  /// Converting one error does not intentionally close the transformed stream;
  /// later events depend on the source stream's behavior after that error.
  @protected
  Stream<Either<F, T>> safeStream<T>(Stream<T> source, {F Function(Object error)? onError}) {
    return source.transform(
      StreamTransformer<T, Either<F, T>>.fromHandlers(
        handleData: (data, sink) => sink.add(right(data)),
        handleError: (error, stack, sink) {
          final failure = onError?.call(error) ?? provideDefaultFailure(error);
          _logFailure(failure, error, stack);
          sink.add(left(failure));
        },
      ),
    );
  }

  /// Logs diagnostic details for a caught repository failure.
  void _logFailure(F failure, Object error, StackTrace stackTrace) {
    Logger.error(
      'Repository operation failed (${failure.code})',
      tag: runtimeType.toString(),
      error: error,
      stackTrace: stackTrace,
    );
  }
}
