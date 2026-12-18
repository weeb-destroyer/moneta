import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'local_storage/user_manager.dart';
import 'local_storage/user_orm.dart';
import 'remote_client/user_api_client.dart';

/// Reads the cached profile and refreshes it when explicitly requested or absent.
@Injectable(as: UserRepository)
class UserRepositoryImpl extends UserRepository {
  /// The remote profile source.
  final UserApiClient _client;

  /// The active user's persisted profile cache.
  final UserManager _manager;

  /// Creates a repository backed by the API and user-scoped cache.
  UserRepositoryImpl(this._client, this._manager);

  /// Returns cached data, fetching when missing or [forceRefresh] is requested.
  @override
  TaskEither<UserFailure, User> get({bool forceRefresh = false}) {
    return safeCall(() async {
      final cached = await _manager.getCurrent();
      if (!forceRefresh && cached != null) return cached.toDomain();
      final UserDto user;
      try {
        user = await _client.get();
      } on Exception {
        if (cached != null) return cached.toDomain();
        rethrow;
      }
      await _manager.save(
        UserOrm(
          id: user.id,
          code: user.code,
          name: user.name,
          role: user.role,
          roleName: user.roleName,
          profilePicture: user.profilePicture,
          email: user.email,
          phoneNumber: user.phoneNumber,
        ),
      );
      return user.toDomain();
    });
  }

  /// Converts technical exceptions to domain profile failures.
  @override
  UserFailure provideDefaultFailure(Object error) {
    return UserUnknownFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
