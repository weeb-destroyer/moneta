import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/contact_api_client.dart';

/// Supabase-backed implementation of [ContactRepository].
@Injectable(as: ContactRepository)
class ContactRepositoryImpl extends ContactRepository {
  /// Remote Supabase API client for contact operations.
  final ContactApiClient _client;

  /// Foreign-key constraint raised when deleting a contact referenced by existing debts.
  static const _debtsContactForeignKey = 'debts_contact_id_fkey';

  /// Creates a contact repository backed by [_client].
  ContactRepositoryImpl(this._client);

  @override
  TaskEither<ContactFailure, List<Contact>> getAll() {
    return safeCall(() async {
      final dtos = await _client.getAll();
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<ContactFailure, Contact> create({required String name, String? phone, String? note}) {
    return safeCall(() async {
      final dto = await _client.create(name: name, phone: phone, note: note);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<ContactFailure, Contact> update({required String id, required String name, String? phone, String? note}) {
    return safeCall(() async {
      final dto = await _client.update(id: id, name: name, phone: phone, note: note);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<ContactFailure, Unit> delete(String id) {
    return safeCall(() async {
      await _client.delete(id);
      return unit;
    });
  }

  @override
  ContactFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException && error.message.contains(_debtsContactForeignKey)) {
      return ContactInUseFailure(debugMessage: error.toString());
    }
    return ContactDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
