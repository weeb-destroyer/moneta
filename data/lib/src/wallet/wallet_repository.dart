import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/wallet_api_client.dart';

/// Supabase-backed implementation of [WalletRepository].
@Injectable(as: WalletRepository)
class WalletRepositoryImpl extends WalletRepository {
  /// Remote Supabase API client for wallet operations.
  final WalletApiClient _client;

  /// Marker message returned by PostgreSQL when a wallet currency change is rejected.
  static const _currencyLockedMessage = 'Cannot change currency_code of a wallet';

  /// Foreign-key constraint name raised when deleting a wallet referenced as a source wallet.
  static const _sourceWalletForeignKeyConstraint = 'transactions_wallet_id_fkey';

  /// Foreign-key constraint name raised when deleting a wallet referenced as a destination wallet.
  static const _destinationWalletForeignKeyConstraint = 'transactions_destination_wallet_id_fkey';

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
  TaskEither<WalletFailure, Wallet> create({
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
    int? sortOrder,
  }) {
    return safeCall(() async {
      final dto = await _client.create(
        name: name,
        type: type,
        currencyCode: currencyCode,
        openingBalanceMinor: openingBalanceMinor,
        includeInTotal: includeInTotal,
        icon: icon,
        color: color,
        sortOrder: sortOrder,
      );
      return dto.toDomain();
    });
  }

  @override
  TaskEither<WalletFailure, Wallet> update({
    required String id,
    required String name,
    required WalletType type,
    required String currencyCode,
    required int openingBalanceMinor,
    bool includeInTotal = true,
    String? icon,
    String? color,
  }) {
    return safeCall(() async {
      final dto = await _client.update(
        id: id,
        name: name,
        type: type,
        currencyCode: currencyCode,
        openingBalanceMinor: openingBalanceMinor,
        includeInTotal: includeInTotal,
        icon: icon,
        color: color,
      );
      return dto.toDomain();
    });
  }

  @override
  TaskEither<WalletFailure, Unit> delete(String id) {
    return safeCall(() async {
      await _client.delete(id);
      return unit;
    });
  }

  @override
  WalletFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException) {
      final message = error.message;
      if (message.contains(_currencyLockedMessage)) {
        return WalletCurrencyLockedFailure(debugMessage: error.toString());
      }
      if (message.contains(_sourceWalletForeignKeyConstraint) ||
          message.contains(_destinationWalletForeignKeyConstraint)) {
        return WalletInUseFailure(debugMessage: error.toString());
      }
    }
    return WalletDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
