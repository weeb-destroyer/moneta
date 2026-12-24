part of 'transaction.dart';

/// Base failure type for transaction operations.
abstract class TransactionFailure extends BaseFailure {
  /// Creates a transaction failure with a stable [code] and category [type].
  const TransactionFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected transaction operation failure.
final class TransactionDefaultFailure extends TransactionFailure {
  /// Creates a default transaction failure.
  const TransactionDefaultFailure({super.type, super.debugMessage}) : super('TRANSACTION_DEFAULT_FAILURE');
}

/// Failure emitted when recording a transaction against an archived wallet.
final class TransactionArchivedWalletFailure extends TransactionFailure {
  /// Stable failure code reported when a selected wallet is archived.
  static const failureCode = 'TRANSACTION_ARCHIVED_WALLET';

  /// Creates an archived-wallet transaction failure.
  const TransactionArchivedWalletFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when recording a transaction against an archived category.
final class TransactionArchivedCategoryFailure extends TransactionFailure {
  /// Stable failure code reported when a selected category is archived.
  static const failureCode = 'TRANSACTION_ARCHIVED_CATEGORY';

  /// Creates an archived-category transaction failure.
  const TransactionArchivedCategoryFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when wallet, category, or ledger references violate transaction constraints.
final class TransactionInvalidReferenceFailure extends TransactionFailure {
  /// Stable failure code reported when transaction references are invalid or mismatched.
  static const failureCode = 'TRANSACTION_INVALID_REFERENCE';

  /// Creates an invalid-reference transaction failure.
  const TransactionInvalidReferenceFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when the transaction amount, destination amount, or exchange rate is invalid.
final class TransactionInvalidAmountFailure extends TransactionFailure {
  /// Stable failure code reported when monetary fields fail validation.
  static const failureCode = 'TRANSACTION_INVALID_AMOUNT';

  /// Creates an invalid-amount transaction failure.
  const TransactionInvalidAmountFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}

/// Failure emitted when attempting to edit or delete a split bill that already has recorded debt settlements.
final class TransactionSplitSettledFailure extends TransactionFailure {
  /// Stable failure code reported when linked split-bill debts already have settlements.
  static const failureCode = 'TRANSACTION_SPLIT_SETTLED';

  /// Creates a split-bill settled failure.
  const TransactionSplitSettledFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}
