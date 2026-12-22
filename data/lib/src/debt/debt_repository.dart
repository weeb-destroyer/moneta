import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/debt_api_client.dart';

/// Supabase-backed implementation of [DebtRepository].
@Injectable(as: DebtRepository)
class DebtRepositoryImpl extends DebtRepository {
  /// Remote Supabase API client for debt and settlement operations.
  final DebtApiClient _client;

  /// Marker message returned when settling more than the remaining debt principal balance.
  static const _exceedsRemainingMessage = 'exceeds remaining';

  /// Marker messages returned when amount or exchange-rate validation fails.
  static const _invalidAmountMarkers = [
    'must be positive',
    'cannot be negative',
    'debts_principal_positive',
    'debts_remaining_bounds',
    'debt_settlements_principal_positive',
    'debt_settlements_interest_non_negative',
    'transactions_exchange_rate_positive',
    'exchange_rate must be 1',
    'base_amount_minor must equal',
  ];

  /// Marker messages returned when linked references (contact, ledger, wallet, category) are invalid.
  static const _invalidReferenceMarkers = [
    'not found',
    'are required',
    'is required',
    'must match debt currency',
    'must belong to the same owner',
    'must belong to the same ledger',
    'archived source wallet',
    'archived category',
    'must match transaction type',
  ];

  /// Creates a debt repository backed by [_client].
  DebtRepositoryImpl(this._client);

  @override
  TaskEither<DebtFailure, List<Debt>> getAll() {
    return safeCall(() async {
      final dtos = await _client.getAll();
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<DebtFailure, Debt> create({
    required String contactId,
    required DebtDirection direction,
    required String title,
    required String currencyCode,
    required int principalMinor,
    required DateTime issuedAt,
    DateTime? dueAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    double exchangeRate = 1.0,
    int? baseAmountMinor,
  }) {
    return safeCall(() async {
      final id = await _client.create(
        contactId: contactId,
        direction: direction,
        title: title,
        currencyCode: currencyCode,
        principalMinor: principalMinor,
        issuedAt: issuedAt,
        dueAt: dueAt,
        note: note,
        recordTransaction: recordTransaction,
        ledgerId: ledgerId,
        walletId: walletId,
        exchangeRate: exchangeRate,
        baseAmountMinor: baseAmountMinor,
      );
      final dto = await _client.getById(id);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<DebtFailure, Debt> update({required String id, required String title, DateTime? dueAt, String? note}) {
    return safeCall(() async {
      final dto = await _client.update(id: id, title: title, dueAt: dueAt, note: note);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<DebtFailure, Debt> recordSettlement({
    required String debtId,
    required int principalMinor,
    int interestMinor = 0,
    required DateTime settledAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    String? interestCategoryId,
    double exchangeRate = 1.0,
    int? basePrincipalMinor,
    int? baseInterestMinor,
  }) {
    return safeCall(() async {
      await _client.recordSettlement(
        debtId: debtId,
        principalMinor: principalMinor,
        interestMinor: interestMinor,
        settledAt: settledAt,
        note: note,
        recordTransaction: recordTransaction,
        ledgerId: ledgerId,
        walletId: walletId,
        interestCategoryId: interestCategoryId,
        exchangeRate: exchangeRate,
        basePrincipalMinor: basePrincipalMinor,
        baseInterestMinor: baseInterestMinor,
      );
      final dto = await _client.getById(debtId);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<DebtFailure, Unit> deleteSettlement(String settlementId) {
    return safeCall(() async {
      await _client.deleteSettlement(settlementId);
      return unit;
    });
  }

  @override
  TaskEither<DebtFailure, Unit> delete(String id) {
    return safeCall(() async {
      await _client.delete(id);
      return unit;
    });
  }

  @override
  DebtFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException) {
      final message = error.message;
      if (message.contains(_exceedsRemainingMessage)) {
        return DebtExceedsRemainingFailure(debugMessage: error.toString());
      }
      if (_invalidAmountMarkers.any(message.contains)) {
        return DebtInvalidAmountFailure(debugMessage: error.toString());
      }
      if (_invalidReferenceMarkers.any(message.contains)) {
        return DebtInvalidReferenceFailure(debugMessage: error.toString());
      }
    }
    return DebtDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
