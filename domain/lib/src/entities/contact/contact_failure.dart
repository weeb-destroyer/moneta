part of 'contact.dart';

/// Base failure type for contact operations.
abstract class ContactFailure extends BaseFailure {
  /// Creates a contact failure with a stable [code] and category [type].
  const ContactFailure(super.code, {super.type, super.debugMessage});
}

/// An unexpected contact operation failure.
final class ContactDefaultFailure extends ContactFailure {
  /// Creates a default contact failure.
  const ContactDefaultFailure({super.type, super.debugMessage}) : super('CONTACT_DEFAULT_FAILURE');
}

/// Failure emitted when attempting to delete a contact that is still referenced by debts.
final class ContactInUseFailure extends ContactFailure {
  /// Stable failure code reported when deleting a contact linked to existing debts.
  static const failureCode = 'CONTACT_IN_USE';

  /// Creates an in-use contact failure.
  const ContactInUseFailure({super.debugMessage}) : super(failureCode, type: FailureType.custom);
}
