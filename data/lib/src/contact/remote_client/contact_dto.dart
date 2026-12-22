part of 'contact_api_client.dart';

/// Serialized contact row returned by Supabase PostgREST.
@freezed
abstract class ContactDto with _$ContactDto {
  /// Creates a contact DTO matching `public.contacts` columns.
  const factory ContactDto({
    /// Unique contact UUID.
    required String id,

    /// Firebase Auth UID of the owning user.
    @JsonKey(name: 'owner_id') required String ownerId,

    /// Display name of the contact.
    required String name,

    /// Whether this contact is archived.
    @JsonKey(name: 'is_archived') required bool isArchived,

    /// Creation timestamp.
    @JsonKey(name: 'created_at') required DateTime createdAt,

    /// Last update timestamp.
    @JsonKey(name: 'updated_at') required DateTime updatedAt,

    /// Optional contact phone number.
    String? phone,

    /// Optional free-form note.
    String? note,
  }) = _ContactDto;

  /// Decodes a [ContactDto] from a JSON map.
  factory ContactDto.fromJson(Map<String, dynamic> json) => _$ContactDtoFromJson(json);
}

/// Domain mapping helpers for [ContactDto].
extension ContactDtoX on ContactDto {
  /// Converts this API response to its domain [Contact] entity.
  Contact toDomain() {
    return Contact(
      id: id,
      ownerId: ownerId,
      name: name,
      phone: phone,
      note: note,
      isArchived: isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
