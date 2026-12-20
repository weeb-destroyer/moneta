import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/category_api_client.dart';

/// Supabase-backed implementation of [CategoryRepository].
@Injectable(as: CategoryRepository)
class CategoryRepositoryImpl extends CategoryRepository {
  /// Remote Supabase API client for category operations.
  final CategoryApiClient _client;

  /// Creates a category repository backed by [_client].
  CategoryRepositoryImpl(this._client);

  @override
  TaskEither<CategoryFailure, List<Category>> getByLedgerId(String ledgerId) {
    return safeCall(() async {
      final dtos = await _client.getByLedgerId(ledgerId);
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  CategoryFailure provideDefaultFailure(Object error) {
    return CategoryDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
