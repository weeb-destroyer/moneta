import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'user_api_client.freezed.dart';
part 'user_api_client.g.dart';
part 'user_dto.dart';

/// Remote client for fetching the authenticated user's profile from Supabase.
class UserApiClient extends RemoteClient {
  /// Supabase table storing user profile records.
  static const _usersTable = 'users';

  /// Creates a user API client backed by the shared Supabase [client].
  const UserApiClient(super.client);

  /// Loads the current user's profile from Supabase.
  Future<UserDto> get() => run(() async {
    final data = await client.from(_usersTable).select().single();
    return UserDto.fromJson(data);
  });
}
