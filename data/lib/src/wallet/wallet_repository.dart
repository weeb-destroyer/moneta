import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/wallet_api_client.dart';

/// Supabase-backed implementation of [WalletRepository].
@Injectable(as: WalletRepository)
class WalletRepositoryImpl extends WalletRepository {
  /// Remote Supabase API client for wallet operations.
  final WalletApiClient _client;

  /// Creates a wallet repository backed by [_client].
  WalletRepositoryImpl(this._client);

  @override
  TaskEither<WalletFailure, List<Wallet>> getAll() {
    return safeCall(() async {
      final dtos = await _client.getAll();
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<WalletFailure, List<Wallet>> getByLedgerId(String ledgerId) {
    return safeCall(() async {
      final dtos = await _client.getByLedgerId(ledgerId);
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  WalletFailure provideDefaultFailure(Object error) {
    return WalletDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
