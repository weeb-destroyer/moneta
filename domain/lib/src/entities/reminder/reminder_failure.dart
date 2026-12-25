part of 'reminder.dart';

/// Base failure type for reminder operations.
abstract class ReminderFailure extends BaseFailure {
  /// Creates a reminder failure with a stable [code] and category [type].
  const ReminderFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected reminder operation failure.
final class ReminderDefaultFailure extends ReminderFailure {
  /// Creates a default reminder failure.
  const ReminderDefaultFailure({super.type, super.debugMessage}) : super('REMINDER_DEFAULT_FAILURE');
}

/// Failure emitted when linking a reminder to a missing, unauthorized, or non-expense transaction.
final class ReminderInvalidTransactionFailure extends ReminderFailure {
  /// Stable failure code reported when the referenced transaction cannot own a reminder.
  static const failureCode = 'REMINDER_INVALID_TRANSACTION';

  /// Creates an invalid-transaction reminder failure.
  const ReminderInvalidTransactionFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}
