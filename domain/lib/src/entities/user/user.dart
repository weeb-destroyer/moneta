import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'user.freezed.dart';
part 'user_repository.dart';
part 'user_failure.dart';

/// Profile details for a Moneta user.
@freezed
abstract class User with _$User {
  const User._();

  /// Creates a user with optional remote profile picture information.
  const factory User({
    /// The stable identifier of this user.
    required UserId id,

    /// The unique business code of this user.
    required String code,

    /// The name displayed for this user.
    required String name,

    /// The stable business role code assigned to this user.
    required String role,

    /// The role name displayed for this user.
    required String roleName,

    /// The optional remote URL of this user's profile picture.
    String? profilePicture,

    /// The user's email address, when available.
    String? email,

    /// The user's phone number, when available.
    String? phoneNumber,
  }) = _User;

  /// Returns [role] trimmed and upper-cased for stable role comparisons.
  String get normalizedRole => role.trim().toUpperCase();
}
