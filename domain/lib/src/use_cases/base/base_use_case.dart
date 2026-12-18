import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../entities/entities.dart';

export 'package:fpdart/fpdart.dart' show Either, left, right;

/// Defines a domain operation that transforms [Input] into [Output].
abstract class BaseUseCase<Input, Output> {
  /// Executes the operation with [input].
  @protected
  TaskEither<BaseFailure, Output> call(Input input);
}
