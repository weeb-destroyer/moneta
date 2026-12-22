import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'contact.freezed.dart';
part 'contact_failure.dart';
part 'contact_repository.dart';

/// A counterparty person or organization associated with tracked debts.
@freezed
abstract class Contact with _$Contact {
  /// Creates a contact entity.
  const factory Contact({
    /// Unique contact identifier (UUID).
    required String id,

    /// Firebase Auth UID of the owning user.
    required String ownerId,

    /// Display name of the contact.
    required String name,

    /// Whether this contact is archived and hidden from new debt forms.
    required bool isArchived,

    /// Timestamp when the contact was created.
    required DateTime createdAt,

    /// Timestamp when the contact was last updated.
    required DateTime updatedAt,

    /// Optional contact phone number.
    String? phone,

    /// Optional free-form note.
    String? note,
  }) = _Contact;
}
