import 'package:domain/domain.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/ledger_api_client.dart';

/// Supabase-backed implementation of [LedgerRepository].
@Injectable(as: LedgerRepository)
class LedgerRepositoryImpl extends LedgerRepository {
  /// Remote Supabase API client for ledger operations.
  final LedgerApiClient _client;

  /// Creates a ledger repository backed by [_client].
  LedgerRepositoryImpl(this._client);

  @override
  TaskEither<LedgerFailure, String> bootstrapPersonalLedger({String? name, String? baseCurrencyCode}) {
    return safeCall(() => _client.bootstrapPersonalLedger(name: name, baseCurrencyCode: baseCurrencyCode));
  }

  /// Marker message returned by PostgreSQL when base currency is locked by existing transactions.
  static const _baseCurrencyLockedMessage = 'Cannot change base_currency_code';

  /// Marker message returned by PostgreSQL when attempting to delete the last remaining ledger.
  static const _lastRemainingMessage = 'Cannot delete the last remaining ledger';

  @override
  TaskEither<LedgerFailure, List<Ledger>> getAll() {
    return safeCall(() async {
      final dtos = await _client.getAll();
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<LedgerFailure, Ledger> create({required String name, required String baseCurrencyCode}) {
    return safeCall(() async {
      final dto = await _client.create(name: name, baseCurrencyCode: baseCurrencyCode);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<LedgerFailure, Ledger> update({
    required String id,
    required String name,
    required String baseCurrencyCode,
  }) {
    return safeCall(() async {
      final dto = await _client.update(id: id, name: name, baseCurrencyCode: baseCurrencyCode);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<LedgerFailure, Ledger> duplicate({
    required String sourceLedgerId,
    required String name,
    required String baseCurrencyCode,
  }) {
    return safeCall(() async {
      final dto = await _client.duplicate(
        sourceLedgerId: sourceLedgerId,
        name: name,
        baseCurrencyCode: baseCurrencyCode,
      );
      return dto.toDomain();
    });
  }

  @override
  TaskEither<LedgerFailure, Unit> delete(String id) {
    return safeCall(() async {
      await _client.delete(id);
      return unit;
    });
  }

  @override
  LedgerFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException && error.message.contains(_baseCurrencyLockedMessage)) {
      return LedgerBaseCurrencyLockedFailure(debugMessage: error.toString());
    }
    if (error is DatabaseException && error.message.contains(_lastRemainingMessage)) {
      return LedgerLastRemainingFailure(debugMessage: error.toString());
    }
    return LedgerDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
