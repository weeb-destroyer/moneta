part of 'contact.dart';

/// Domain contract for reading and managing debt counterparties.
abstract class ContactRepository extends BaseRepository<ContactFailure> {
  /// Returns active contacts owned by the signed-in user ordered by name.
  TaskEither<ContactFailure, List<Contact>> getAll();

  /// Creates a new contact owned by the signed-in user.
  TaskEither<ContactFailure, Contact> create({required String name, String? phone, String? note});

  /// Updates an existing contact identified by [id].
  TaskEither<ContactFailure, Contact> update({required String id, required String name, String? phone, String? note});

  /// Deletes a contact identified by [id] when it has no associated debts.
  TaskEither<ContactFailure, Unit> delete(String id);
}
