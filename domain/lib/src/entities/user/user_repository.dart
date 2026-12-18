part of 'user.dart';

/// Provides the signed-in user's profile from the current cache or remote source.
abstract class UserRepository extends BaseRepository<UserFailure> {
  /// Reads cached data unless [forceRefresh] is true or the cache is empty.
  ///
  /// A failed API refresh falls back to cached data when available.
  TaskEither<UserFailure, User> get({bool forceRefresh = false});
}
