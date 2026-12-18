part of 'user_api_client.dart';

/// Serialized user profile returned by the remote user API.
@freezed
abstract class UserDto with _$UserDto {
  /// Creates a user response with an optional profile picture URL.
  const factory UserDto({
    /// The user identifier returned by the API.
    required int id,

    /// The unique code returned by the API.
    required String code,

    /// The name returned by the API.
    required String name,

    /// The business role code returned by the API.
    required String role,

    /// The role name returned by the API.
    required String roleName,

    /// The optional remote URL of the user's profile picture.
    String? profilePicture,

    /// The optional email address returned by the API.
    String? email,

    /// The optional phone number returned by the API.
    String? phoneNumber,
  }) = _UserDto;

  /// Decodes a [UserDto] from a JSON map.
  factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);
}

/// Domain mapping helpers for [UserDto].
extension UserX on UserDto {
  /// Converts this API response to its domain representation.
  User toDomain() {
    return User(
      id: UserId(id),
      code: code,
      name: name,
      role: role,
      roleName: roleName,
      profilePicture: profilePicture,
      email: email,
      phoneNumber: phoneNumber,
    );
  }
}
