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

  @override
  TaskEither<LedgerFailure, List<Ledger>> getAll() {
    return safeCall(() async {
      final dtos = await _client.getAll();
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  LedgerFailure provideDefaultFailure(Object error) {
    return LedgerDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
