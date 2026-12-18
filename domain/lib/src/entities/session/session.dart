import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'session.freezed.dart';
part 'session_repository.dart';
part 'session_failure.dart';

/// Authenticated session details for the currently signed-in user.
@freezed
abstract class Session with _$Session {
  /// Creates an authenticated session snapshot.
  const factory Session({
    /// Stable unique identifier assigned by the authentication provider.
    required String userId,

    /// Primary email address associated with the signed-in account, if available.
    String? email,

    /// Human-readable display name associated with the signed-in account, if available.
    String? displayName,

    /// Remote profile image URL associated with the signed-in account, if available.
    String? photoUrl,
  }) = _Session;
}
