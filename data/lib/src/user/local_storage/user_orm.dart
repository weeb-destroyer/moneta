import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';

/// Persisted representation of the signed-in user's profile.
class UserOrm {
  /// The stable user identifier.
  int id;

  /// The cached business code, empty for records saved before codes were available.
  String code;

  /// The name displayed for this user.
  String name;

  /// The stable business role code assigned to this user.
  String role;

  /// The role name displayed for this user.
  String roleName;

  /// The optional remote URL of this user's profile picture.
  String? profilePicture;

  /// The user's cached email address, when available.
  String? email;

  /// The user's cached phone number, when available.
  String? phoneNumber;

  /// Creates a persisted user record.
  UserOrm({
    required this.id,
    this.code = '',
    required this.name,
    required this.role,
    required this.roleName,
    this.profilePicture,
    this.email,
    this.phoneNumber,
  });

  /// Decodes a persisted user profile from JSON.
  factory UserOrm.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final role = json['role'];
    final roleName = json['roleName'];
    if (id is! int || name is! String || role is! String || roleName is! String) {
      throw const FormatException('Invalid persisted user profile.');
    }
    return UserOrm(
      id: id,
      code: json['code'] is String ? json['code'] as String : '',
      name: name,
      role: role,
      roleName: roleName,
      profilePicture: json['profilePicture'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
    );
  }

  /// Encodes this persisted user profile to JSON.
  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'role': role,
    'roleName': roleName,
    'profilePicture': profilePicture,
    'email': email,
    'phoneNumber': phoneNumber,
  };

  /// Converts this persisted record to its domain representation.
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

  /// Creates a persisted record from [user].
  static UserOrm fromDomain(User user) {
    return UserOrm(
      id: user.id.value,
      code: user.code,
      name: user.name,
      role: user.role,
      roleName: user.roleName,
      profilePicture: user.profilePicture,
      email: user.email,
      phoneNumber: user.phoneNumber,
    );
  }
}
