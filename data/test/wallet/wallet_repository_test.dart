import 'package:data/src/wallet/remote_client/wallet_api_client.dart';
import 'package:data/src/wallet/wallet_repository.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimal [WalletApiClient] stub returning configured DTOs or throwing a configured error.
class _FakeWalletApiClient extends WalletApiClient {
  /// Error thrown on the next operation, if non-null.
  final Exception? errorToThrow;

  /// DTO returned by [create] or [update] when no error is configured.
  final WalletDto? dtoToReturn;

  /// Last `color` argument passed to [create] or [update].
  String? lastColor;

  /// Creates a fake wallet API client backed by a dummy [SupabaseClient].
  _FakeWalletApiClient({this.errorToThrow, this.dtoToReturn})
    : super(SupabaseClient('https://example.supabase.co', 'anon-key'));

  @override
  Future<WalletDto> create({
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
    int? sortOrder,
  }) async {
    lastColor = color;
    final error = errorToThrow;
    if (error != null) throw error;
    final dto = dtoToReturn;
    if (dto != null) return dto;
    throw UnimplementedError();
  }

  @override
  Future<WalletDto> update({
    required String id,
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
  }) async {
    lastColor = color;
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
  final sampleDto = WalletDto.fromJson(<String, dynamic>{
    'id': 'wallet-1',
    'owner_id': 'uid-123',
    'name': 'Vietcombank',
    'type': 'bank',
    'currency_code': 'VND',
    'opening_balance_minor': 5000000,
    'current_balance_minor': 4200000,
    'icon': 'landmark',
    'color': null,
    'sort_order': 2,
    'is_archived': false,
    'created_at': timestamp.toIso8601String(),
    'updated_at': timestamp.toIso8601String(),
    'source_transactions': const [
      {'count': 3},
    ],
    'destination_transactions': const [
      {'count': 2},
    ],
  });

  group('WalletDto.toDomain', () {
    test('sums source and destination transaction counts and defaults includeInTotal to true', () {
      final wallet = sampleDto.toDomain();

      expect(wallet.id, 'wallet-1');
      expect(wallet.type, WalletType.bank);
      expect(wallet.currencyCode, 'VND');
      expect(wallet.openingBalanceMinor, 5000000);
      expect(wallet.currentBalanceMinor, 4200000);
      expect(wallet.includeInTotal, isTrue);
      expect(wallet.transactionCount, 5);
    });

    test('maps include_in_total false to domain Wallet', () {
      final excludedDto = WalletDto.fromJson(<String, dynamic>{
        'id': 'wallet-2',
        'owner_id': 'uid-123',
        'name': 'Tiết kiệm dài hạn',
        'type': 'savings',
        'currency_code': 'VND',
        'opening_balance_minor': 10000000,
        'current_balance_minor': 10000000,
        'sort_order': 3,
        'is_archived': false,
        'include_in_total': false,
        'created_at': timestamp.toIso8601String(),
        'updated_at': timestamp.toIso8601String(),
      });

      expect(excludedDto.toDomain().includeInTotal, isFalse);
    });
  });

  group('WalletRepositoryImpl.provideDefaultFailure', () {
    test('maps currency locked DatabaseException to WalletCurrencyLockedFailure', () {
      final repo = WalletRepositoryImpl(_FakeWalletApiClient());
      final failure = repo.provideDefaultFailure(
        const DatabaseException('22023 | Cannot change currency_code of a wallet that already has transactions.'),
      );

      expect(failure, isA<WalletCurrencyLockedFailure>());
      expect(failure.code, WalletCurrencyLockedFailure.failureCode);
      expect(failure.type, FailureType.custom);
    });

    test('maps source and destination wallet foreign key errors to WalletInUseFailure', () {
      final repo = WalletRepositoryImpl(_FakeWalletApiClient());
      final fromSource = repo.provideDefaultFailure(
        const DatabaseException(
          '23503 | update or delete on table "wallets" violates foreign key constraint "transactions_wallet_id_fkey"',
        ),
      );
      final fromDestination = repo.provideDefaultFailure(
        const DatabaseException(
          '23503 | update or delete on table "wallets" violates foreign key constraint '
          '"transactions_destination_wallet_id_fkey"',
        ),
      );

      expect(fromSource, isA<WalletInUseFailure>());
      expect(fromDestination, isA<WalletInUseFailure>());
      expect(fromSource.code, WalletInUseFailure.failureCode);
      expect(fromSource.type, FailureType.custom);
    });

    test('maps NetworkException to WalletDefaultFailure with FailureType.network', () {
      final repo = WalletRepositoryImpl(_FakeWalletApiClient());
      final failure = repo.provideDefaultFailure(const NetworkException('No connection'));

      expect(failure, isA<WalletDefaultFailure>());
      expect(failure.type, FailureType.network);
    });
  });

  group('WalletRepositoryImpl CRUD', () {
    test('create maps returned DTO to domain Wallet and propagates failures', () async {
      final succeedingRepo = WalletRepositoryImpl(_FakeWalletApiClient(dtoToReturn: sampleDto));
      final okResult = await succeedingRepo
          .create(
            name: 'Vietcombank',
            type: WalletType.bank,
            currencyCode: 'VND',
            openingBalanceMinor: 5000000,
            icon: 'landmark',
            sortOrder: 2,
          )
          .run();
      expect(okResult.isRight(), isTrue);
      okResult.fold((_) => fail('Expected success'), (wallet) {
        expect(wallet.id, 'wallet-1');
        expect(wallet.ownerId, 'uid-123');
        expect(wallet.type, WalletType.bank);
        expect(wallet.transactionCount, 5);
      });

      final failingRepo = WalletRepositoryImpl(_FakeWalletApiClient(errorToThrow: const NetworkException('Offline')));
      final failResult = await failingRepo
          .create(name: 'Vietcombank', type: WalletType.bank, currencyCode: 'VND', openingBalanceMinor: 0)
          .run();
      expect(failResult.isLeft(), isTrue);
      failResult.fold((failure) => expect(failure.type, FailureType.network), (_) => fail('Expected failure'));
    });

    test('update maps returned DTO to domain Wallet and propagates WalletCurrencyLockedFailure', () async {
      final succeedingRepo = WalletRepositoryImpl(_FakeWalletApiClient(dtoToReturn: sampleDto));
      final okResult = await succeedingRepo
          .update(
            id: 'wallet-1',
            name: 'Vietcombank',
            type: WalletType.bank,
            currencyCode: 'VND',
            openingBalanceMinor: 5000000,
          )
          .run();
      expect(okResult.isRight(), isTrue);

      final failingRepo = WalletRepositoryImpl(
        _FakeWalletApiClient(
          errorToThrow: const DatabaseException(
            '22023 | Cannot change currency_code of a wallet that already has transactions.',
          ),
        ),
      );
      final failResult = await failingRepo
          .update(
            id: 'wallet-1',
            name: 'Vietcombank',
            type: WalletType.bank,
            currencyCode: 'USD',
            openingBalanceMinor: 5000000,
          )
          .run();
      expect(failResult.isLeft(), isTrue);
      failResult.fold(
        (failure) => expect(failure, isA<WalletCurrencyLockedFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('delete propagates WalletInUseFailure and succeeds when no error is thrown', () async {
      final failingRepo = WalletRepositoryImpl(
        _FakeWalletApiClient(
          errorToThrow: const DatabaseException(
            '23503 | violates foreign key constraint "transactions_wallet_id_fkey"',
          ),
        ),
      );
      final failResult = await failingRepo.delete('wallet-1').run();
      expect(failResult.isLeft(), isTrue);
      failResult.fold((failure) => expect(failure, isA<WalletInUseFailure>()), (_) => fail('Expected failure'));

      final succeedingRepo = WalletRepositoryImpl(_FakeWalletApiClient());
      final okResult = await succeedingRepo.delete('wallet-1').run();
      expect(okResult.isRight(), isTrue);
    });
  });
}
