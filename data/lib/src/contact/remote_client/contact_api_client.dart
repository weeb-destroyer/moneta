import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'contact_api_client.freezed.dart';
part 'contact_api_client.g.dart';
part 'contact_dto.dart';

/// Remote client for reading, creating, updating, and deleting debt contacts in Supabase.
class ContactApiClient extends RemoteClient {
  /// Supabase table storing user-owned debt contacts.
  static const _contactsTable = 'contacts';

  /// Primary key column identifying a contact row.
  static const _idColumn = 'id';

  /// Column storing the display name.
  static const _nameColumn = 'name';

  /// Column storing the optional phone number.
  static const _phoneColumn = 'phone';

  /// Column storing the optional note.
  static const _noteColumn = 'note';

  /// Column filtering archived contacts.
  static const _isArchivedColumn = 'is_archived';

  /// Creates a contact API client backed by the shared Supabase [client].
  const ContactApiClient(super.client);

  /// Returns active contacts owned by the signed-in user ordered alphabetically by name.
  Future<List<ContactDto>> getAll() => run(() async {
    final rows = await client
        .from(_contactsTable)
        .select()
        .eq(_isArchivedColumn, false)
        .order(_nameColumn, ascending: true);
    return rows.map(ContactDto.fromJson).toList(growable: false);
  });

  /// Creates a new contact row and returns the created DTO.
  Future<ContactDto> create({required String name, String? phone, String? note}) => run(() async {
    final payload = <String, dynamic>{
      _nameColumn: name.trim(),
      _phoneColumn: _normalizeOptional(phone),
      _noteColumn: _normalizeOptional(note),
    };
    final row = await client.from(_contactsTable).insert(payload).select().single();
    return ContactDto.fromJson(row);
  });

  /// Updates an existing contact identified by [id] and returns the updated DTO.
  Future<ContactDto> update({required String id, required String name, String? phone, String? note}) => run(() async {
    final payload = <String, dynamic>{
      _nameColumn: name.trim(),
      _phoneColumn: _normalizeOptional(phone),
      _noteColumn: _normalizeOptional(note),
    };
    final row = await client.from(_contactsTable).update(payload).eq(_idColumn, id).select().single();
    return ContactDto.fromJson(row);
  });

  /// Permanently deletes the contact row identified by [id].
  Future<void> delete(String id) => run(() async {
    await client.from(_contactsTable).delete().eq(_idColumn, id);
  });
}

/// Trims an optional string and returns `null` when empty.
String? _normalizeOptional(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}
