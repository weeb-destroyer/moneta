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
