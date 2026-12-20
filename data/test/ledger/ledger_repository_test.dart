import 'package:data/src/ledger/ledger_repository.dart';
import 'package:data/src/ledger/remote_client/ledger_api_client.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimal [LedgerApiClient] stub throwing a configured error from [update] / [create] / [duplicate].
class _FakeLedgerApiClient extends LedgerApiClient {
  /// Error thrown on the next operation, if non-null.
  final Exception? errorToThrow;

  /// Creates a fake ledger API client backed by a dummy [SupabaseClient].
  _FakeLedgerApiClient({this.errorToThrow}) : super(SupabaseClient('https://example.supabase.co', 'anon-key'));

  @override
  Future<LedgerDto> update({required String id, required String name, required String baseCurrencyCode}) async {
    final error = errorToThrow;
    if (error != null) throw error;
    throw UnimplementedError();
  }

  @override
  Future<void> delete(String id) async {
    final error = errorToThrow;
    if (error != null) throw error;
  }
}

void main() {
  group('LedgerRepositoryImpl.provideDefaultFailure', () {
    test('maps base currency locked DatabaseException to LedgerBaseCurrencyLockedFailure', () {
      final repo = LedgerRepositoryImpl(_FakeLedgerApiClient());
      final failure = repo.provideDefaultFailure(
        const DatabaseException('22023 | Cannot change base_currency_code of a ledger that already has transactions.'),
      );

      expect(failure, isA<LedgerBaseCurrencyLockedFailure>());
      expect(failure.code, 'LEDGER_BASE_CURRENCY_LOCKED');
      expect(failure.type, FailureType.custom);
    });

    test('maps NetworkException to LedgerDefaultFailure with FailureType.network', () {
      final repo = LedgerRepositoryImpl(_FakeLedgerApiClient());
      final failure = repo.provideDefaultFailure(const NetworkException('No connection'));

      expect(failure, isA<LedgerDefaultFailure>());
      expect(failure.type, FailureType.network);
    });

    test('update propagates LedgerBaseCurrencyLockedFailure via TaskEither', () async {
      final repo = LedgerRepositoryImpl(
        _FakeLedgerApiClient(
          errorToThrow: const DatabaseException(
            '22023 | Cannot change base_currency_code of a ledger that already has transactions.',
          ),
        ),
      );

      final result = await repo.update(id: 'ledger-1', name: 'Personal', baseCurrencyCode: 'USD').run();
      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<LedgerBaseCurrencyLockedFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('maps last remaining ledger DatabaseException to LedgerLastRemainingFailure', () {
      final repo = LedgerRepositoryImpl(_FakeLedgerApiClient());
      final failure = repo.provideDefaultFailure(
        const DatabaseException('22023 | Cannot delete the last remaining ledger.'),
      );

      expect(failure, isA<LedgerLastRemainingFailure>());
      expect(failure.code, LedgerLastRemainingFailure.failureCode);
      expect(failure.type, FailureType.custom);
    });

    test('delete propagates LedgerLastRemainingFailure and succeeds when no error is thrown', () async {
      final failingRepo = LedgerRepositoryImpl(
        _FakeLedgerApiClient(errorToThrow: const DatabaseException('22023 | Cannot delete the last remaining ledger.')),
      );
      final failedResult = await failingRepo.delete('ledger-1').run();
      expect(failedResult.isLeft(), isTrue);
      failedResult.fold(
        (failure) => expect(failure, isA<LedgerLastRemainingFailure>()),
        (_) => fail('Expected failure'),
      );

      final succeedingRepo = LedgerRepositoryImpl(_FakeLedgerApiClient());
      final okResult = await succeedingRepo.delete('ledger-1').run();
      expect(okResult.isRight(), isTrue);
    });
  });
}
