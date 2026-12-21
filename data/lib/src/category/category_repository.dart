import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/category_api_client.dart';

/// Supabase-backed implementation of [CategoryRepository].
@Injectable(as: CategoryRepository)
class CategoryRepositoryImpl extends CategoryRepository {
  /// Remote Supabase API client for category operations.
  final CategoryApiClient _client;

  /// Marker message returned by PostgreSQL when a category type change is rejected.
  static const _typeLockedMessage = 'Cannot change type of a category';

  /// Marker message returned when assigning a parent to a category that already has children.
  static const _cannotAssignParentWithChildrenMessage =
      'Cannot assign a parent to a category that already has children';

  /// Foreign-key constraint name raised when deleting a category that has child categories.
  static const _parentForeignKeyConstraint = 'categories_parent_id_fkey';

  /// Foreign-key constraint name raised when deleting a category referenced by transactions.
  static const _transactionForeignKeyConstraint = 'transactions_category_id_fkey';

  /// Marker message returned when a parent category reference is missing or mismatched.
  static const _invalidParentMessage = 'Parent category';

  /// Marker message returned when a hierarchy exceeds two levels.
  static const _maxDepthMessage = 'at most 2 levels';

  /// Check constraint name raised when a category references itself as parent.
  static const _selfParentConstraint = 'categories_no_self_parent';

  /// Marker message returned when attempting to delete a protected system category.
  static const _systemProtectedMessage = 'Cannot delete a protected system category';

  /// Creates a category repository backed by [_client].
  CategoryRepositoryImpl(this._client);

  @override
  TaskEither<CategoryFailure, List<Category>> getAll() {
    return safeCall(() async {
      final dtos = await _client.getAll();
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<CategoryFailure, List<Category>> getByLedgerId(String ledgerId) {
    return safeCall(() async {
      final dtos = await _client.getByLedgerId(ledgerId);
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<CategoryFailure, Category> create({
    required String ledgerId,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
    int? sortOrder,
  }) {
    return safeCall(() async {
      final dto = await _client.create(
        ledgerId: ledgerId,
        name: name,
        type: type,
        parentId: parentId,
        color: color,
        sortOrder: sortOrder,
      );
      return dto.toDomain();
    });
  }

  @override
  TaskEither<CategoryFailure, Category> update({
    required String id,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
  }) {
    return safeCall(() async {
      final dto = await _client.update(id: id, name: name, type: type, parentId: parentId, color: color);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<CategoryFailure, Unit> delete(String id) {
    return safeCall(() async {
      await _client.delete(id);
      return unit;
    });
  }

  @override
  CategoryFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException) {
      final message = error.message;
      if (message.contains(_typeLockedMessage)) {
        return CategoryTypeLockedFailure(debugMessage: error.toString());
      }
      if (message.contains(_cannotAssignParentWithChildrenMessage) || message.contains(_parentForeignKeyConstraint)) {
        return CategoryHasChildrenFailure(debugMessage: error.toString());
      }
      if (message.contains(_transactionForeignKeyConstraint)) {
        return CategoryInUseFailure(debugMessage: error.toString());
      }
      if (message.contains(_invalidParentMessage) ||
          message.contains(_maxDepthMessage) ||
          message.contains(_selfParentConstraint)) {
        return CategoryInvalidParentFailure(debugMessage: error.toString());
      }
      if (message.contains(_systemProtectedMessage)) {
        return CategorySystemProtectedFailure(debugMessage: error.toString());
      }
    }
    return CategoryDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
