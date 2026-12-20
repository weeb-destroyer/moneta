part of 'ledger.dart';

/// Base failure type for ledger operations.
abstract class LedgerFailure extends BaseFailure {
  /// Creates a ledger failure with a stable [code] and category [type].
  const LedgerFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected ledger operation failure.
final class LedgerDefaultFailure extends LedgerFailure {
  /// Creates a default ledger failure.
  const LedgerDefaultFailure({super.type, super.debugMessage}) : super('LEDGER_DEFAULT_FAILURE');
}

/// Failure emitted when attempting to change the base currency of a ledger that already has transactions.
final class LedgerBaseCurrencyLockedFailure extends LedgerFailure {
  /// Stable failure code reported when base currency updates are rejected.
  static const failureCode = 'LEDGER_BASE_CURRENCY_LOCKED';

  /// Creates a base-currency-locked ledger failure.
  const LedgerBaseCurrencyLockedFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when attempting to delete the user's last remaining ledger.
final class LedgerLastRemainingFailure extends LedgerFailure {
  /// Stable failure code reported when deleting the last remaining ledger is rejected.
  static const failureCode = 'LEDGER_LAST_REMAINING';

  /// Creates a last-remaining-ledger failure.
  const LedgerLastRemainingFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}
