part of 'debt.dart';

/// Base failure type for debt and settlement operations.
abstract class DebtFailure extends BaseFailure {
  /// Creates a debt failure with a stable [code] and category [type].
  const DebtFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected debt operation failure.
final class DebtDefaultFailure extends DebtFailure {
  /// Creates a default debt failure.
  const DebtDefaultFailure({super.type, super.debugMessage}) : super('DEBT_DEFAULT_FAILURE');
}

/// Failure emitted when a settlement principal amount exceeds the remaining debt balance.
final class DebtExceedsRemainingFailure extends DebtFailure {
  /// Stable failure code reported when settling more than the remaining balance.
  static const failureCode = 'DEBT_EXCEEDS_REMAINING';

  /// Creates an exceeds-remaining failure.
  const DebtExceedsRemainingFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when a debt references a missing or mismatched contact, wallet, ledger, or category.
final class DebtInvalidReferenceFailure extends DebtFailure {
  /// Stable failure code reported when a linked record violates debt rules.
  static const failureCode = 'DEBT_INVALID_REFERENCE';

  /// Creates an invalid-reference debt failure.
  const DebtInvalidReferenceFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when a debt or settlement amount violates positive/non-negative rules.
final class DebtInvalidAmountFailure extends DebtFailure {
  /// Stable failure code reported when an amount or rate is invalid.
  static const failureCode = 'DEBT_INVALID_AMOUNT';

  /// Creates an invalid-amount debt failure.
  const DebtInvalidAmountFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}
