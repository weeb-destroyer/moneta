import 'package:data/src/category/category_repository.dart';
import 'package:data/src/category/remote_client/category_api_client.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimal [CategoryApiClient] stub returning configured DTOs or throwing a configured error.
class _FakeCategoryApiClient extends CategoryApiClient {
  /// Error thrown on the next operation, if non-null.
  final Exception? errorToThrow;

  /// DTO returned by [create] or [update] when no error is configured.
  final CategoryDto? dtoToReturn;

  /// Creates a fake category API client backed by a dummy [SupabaseClient].
  _FakeCategoryApiClient({this.errorToThrow, this.dtoToReturn})
    : super(SupabaseClient('https://example.supabase.co', 'anon-key'));

  @override
  Future<CategoryDto> create({
    required String ledgerId,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
    int? sortOrder,
  }) async {
    final error = errorToThrow;
    if (error != null) throw error;
    final dto = dtoToReturn;
    if (dto != null) return dto;
    throw UnimplementedError();
  }

  @override
  Future<CategoryDto> update({
    required String id,
    required String name,
    required CategoryType type,
    String? parentId,
    String? color,
  }) async {
    final error = errorToThrow;
    if (error != null) throw error;
    final dto = dtoToReturn;
    if (dto != null) return dto;
    throw UnimplementedError();
  }

  @override
  Future<void> delete(String id) async {
    final error = errorToThrow;
    if (error != null) throw error;
  }
}

void main() {
  final timestamp = DateTime.utc(2026, 12, 20);
  final sampleDto = CategoryDto(
    id: 'cat-1',
    ledgerId: 'ledger-1',
    name: 'Food',
    type: 'expense',
    sortOrder: 1,
    isSystem: false,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    color: '#E11D48',
  );

  group('CategoryRepositoryImpl.provideDefaultFailure', () {
    test('maps type locked DatabaseException to CategoryTypeLockedFailure', () {
      final repo = CategoryRepositoryImpl(_FakeCategoryApiClient());
      final failure = repo.provideDefaultFailure(
        const DatabaseException('22023 | Cannot change type of a category that already has transactions.'),
      );

      expect(failure, isA<CategoryTypeLockedFailure>());
      expect(failure.code, CategoryTypeLockedFailure.failureCode);
      expect(failure.type, FailureType.custom);
    });

    test('maps parent constraint and child check errors to CategoryHasChildrenFailure', () {
      final repo = CategoryRepositoryImpl(_FakeCategoryApiClient());
      final fromTrigger = repo.provideDefaultFailure(
        const DatabaseException('22023 | Cannot assign a parent to a category that already has children.'),
      );
      final fromForeignKey = repo.provideDefaultFailure(
        const DatabaseException(
          '23503 | update or delete on table "categories" violates foreign key constraint "categories_parent_id_fkey"',
        ),
      );

      expect(fromTrigger, isA<CategoryHasChildrenFailure>());
      expect(fromForeignKey, isA<CategoryHasChildrenFailure>());
      expect(fromTrigger.code, CategoryHasChildrenFailure.failureCode);
      expect(fromTrigger.type, FailureType.custom);
    });

    test('maps transaction foreign key error to CategoryInUseFailure', () {
      final repo = CategoryRepositoryImpl(_FakeCategoryApiClient());
      final failure = repo.provideDefaultFailure(
        const DatabaseException(
          '23503 | update or delete on table "categories" violates foreign key constraint "transactions_category_id_fkey"',
        ),
      );

      expect(failure, isA<CategoryInUseFailure>());
      expect(failure.code, CategoryInUseFailure.failureCode);
      expect(failure.type, FailureType.custom);
    });

    test('maps invalid parent errors to CategoryInvalidParentFailure', () {
      final repo = CategoryRepositoryImpl(_FakeCategoryApiClient());
      final notFound = repo.provideDefaultFailure(const DatabaseException('23503 | Parent category not found.'));
      final depthExceeded = repo.provideDefaultFailure(
        const DatabaseException('22023 | Categories support at most 2 levels (parent and child).'),
      );
      final selfParent = repo.provideDefaultFailure(
        const DatabaseException(
          '23514 | new row for relation "categories" violates check constraint "categories_no_self_parent"',
        ),
      );

      expect(notFound, isA<CategoryInvalidParentFailure>());
      expect(depthExceeded, isA<CategoryInvalidParentFailure>());
      expect(selfParent, isA<CategoryInvalidParentFailure>());
      expect(notFound.code, CategoryInvalidParentFailure.failureCode);
      expect(notFound.type, FailureType.custom);
    });

    test('maps protected system category delete error to CategorySystemProtectedFailure', () {
      final repo = CategoryRepositoryImpl(_FakeCategoryApiClient());
      final failure = repo.provideDefaultFailure(
        const DatabaseException('22023 | Cannot delete a protected system category.'),
      );

      expect(failure, isA<CategorySystemProtectedFailure>());
      expect(failure.code, CategorySystemProtectedFailure.failureCode);
      expect(failure.type, FailureType.custom);
    });

    test('maps NetworkException to CategoryDefaultFailure with FailureType.network', () {
      final repo = CategoryRepositoryImpl(_FakeCategoryApiClient());
      final failure = repo.provideDefaultFailure(const NetworkException('No connection'));

      expect(failure, isA<CategoryDefaultFailure>());
      expect(failure.type, FailureType.network);
    });
  });

  group('CategoryRepositoryImpl CRUD', () {
    test('create maps returned DTO to domain Category and propagates failures', () async {
      final succeedingRepo = CategoryRepositoryImpl(_FakeCategoryApiClient(dtoToReturn: sampleDto));
      final okResult = await succeedingRepo
          .create(ledgerId: 'ledger-1', name: 'Food', type: CategoryType.expense, color: '#E11D48', sortOrder: 1)
          .run();
      expect(okResult.isRight(), isTrue);
      okResult.fold((_) => fail('Expected success'), (category) {
        expect(category.id, 'cat-1');
        expect(category.type, CategoryType.expense);
        expect(category.color, '#E11D48');
      });

      final failingRepo = CategoryRepositoryImpl(
        _FakeCategoryApiClient(
          errorToThrow: const DatabaseException('22023 | Parent category type must match child category type.'),
        ),
      );
      final failResult = await failingRepo
          .create(ledgerId: 'ledger-1', name: 'Sub', type: CategoryType.income, parentId: 'cat-1')
          .run();
      expect(failResult.isLeft(), isTrue);
      failResult.fold(
        (failure) => expect(failure, isA<CategoryInvalidParentFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('update maps returned DTO to domain Category and propagates CategoryTypeLockedFailure', () async {
      final succeedingRepo = CategoryRepositoryImpl(_FakeCategoryApiClient(dtoToReturn: sampleDto));
      final okResult = await succeedingRepo.update(id: 'cat-1', name: 'Food', type: CategoryType.expense).run();
      expect(okResult.isRight(), isTrue);

      final failingRepo = CategoryRepositoryImpl(
        _FakeCategoryApiClient(
          errorToThrow: const DatabaseException('22023 | Cannot change type of a category that has child categories.'),
        ),
      );
      final failResult = await failingRepo.update(id: 'cat-1', name: 'Food', type: CategoryType.income).run();
      expect(failResult.isLeft(), isTrue);
      failResult.fold((failure) => expect(failure, isA<CategoryTypeLockedFailure>()), (_) => fail('Expected failure'));
    });

    test('delete propagates CategoryInUseFailure and succeeds when no error is thrown', () async {
      final failingRepo = CategoryRepositoryImpl(
        _FakeCategoryApiClient(
          errorToThrow: const DatabaseException(
            '23503 | violates foreign key constraint "transactions_category_id_fkey"',
          ),
        ),
      );
      final failResult = await failingRepo.delete('cat-1').run();
      expect(failResult.isLeft(), isTrue);
      failResult.fold((failure) => expect(failure, isA<CategoryInUseFailure>()), (_) => fail('Expected failure'));

      final succeedingRepo = CategoryRepositoryImpl(_FakeCategoryApiClient());
      final okResult = await succeedingRepo.delete('cat-1').run();
      expect(okResult.isRight(), isTrue);
    });
  });
}
