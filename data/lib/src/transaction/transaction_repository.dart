import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/transaction_api_client.dart';

/// Supabase-backed implementation of [TransactionRepository].
@Injectable(as: TransactionRepository)
class TransactionRepositoryImpl extends TransactionRepository {
  /// Remote Supabase API client for transaction operations.
  final TransactionApiClient _client;

  /// Marker message returned when recording a transaction with an archived source wallet.
  static const _archivedSourceWalletMessage = 'archived source wallet';

  /// Marker message returned when transferring to an archived destination wallet.
  static const _archivedDestinationWalletMessage = 'archived destination wallet';

  /// Marker message returned when recording a transaction with an archived category.
  static const _archivedCategoryMessage = 'archived category';

  /// Marker messages returned when referenced wallets, categories, or shape rules are invalid.
  static const _invalidReferenceMarkers = [
    'not found',
    'must belong to the same ledger',
    'must match source wallet currency_code',
    'must match destination wallet currency_code',
    'must match transaction type',
    'transactions_shape_valid',
    'Cannot directly delete a transaction linked to a debt',
  ];

  /// Marker messages returned when amount or exchange-rate validation fails.
  static const _invalidAmountMarkers = [
    'transactions_amount_positive',
    'transactions_base_amount_positive',
    'transactions_exchange_rate_positive',
    'exchange_rate must be 1',
    'base_amount_minor must equal',
    'destination_amount_minor must equal',
  ];

  /// Creates a transaction repository backed by [_client].
  TransactionRepositoryImpl(this._client);

  @override
  TaskEither<TransactionFailure, List<Transaction>> getAll({
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
  }) {
    return safeCall(() async {
      final dtos = await _client.getAll(startAt: startAt, endAt: endAt, dateBasis: dateBasis);
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<TransactionFailure, List<Transaction>> getByLedgerId({
    required String ledgerId,
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
  }) {
    return safeCall(() async {
      final dtos = await _client.getByLedgerId(
        ledgerId: ledgerId,
        startAt: startAt,
        endAt: endAt,
        dateBasis: dateBasis,
      );
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<TransactionFailure, Transaction> create({
    required String ledgerId,
    required TransactionType type,
    required DateTime transactedAt,
    required String walletId,
    required int amountMinor,
    required String currencyCode,
    required int baseAmountMinor,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? categoryId,
    String? destinationWalletId,
    int? destinationAmountMinor,
    String? destinationCurrencyCode,
    String? description,
    String? note,
  }) {
    return safeCall(() async {
      final effectiveIncurredAt = (type == TransactionType.transfer || type.isDebtCashFlow)
          ? transactedAt
          : (incurredAt ?? transactedAt);
      final trimmedDescription = description?.trim();
      final trimmedNote = note?.trim();
      final request = TransactionCreateRequestDto(
        ledgerId: ledgerId,
        type: encodeTransactionType(type),
        transactedAt: transactedAt.toUtc().toIso8601String(),
        incurredAt: effectiveIncurredAt.toUtc().toIso8601String(),
        walletId: walletId,
        amountMinor: amountMinor,
        currencyCode: currencyCode.trim().toUpperCase(),
        exchangeRate: exchangeRate,
        baseAmountMinor: baseAmountMinor,
        categoryId: type == TransactionType.transfer ? null : categoryId,
        destinationWalletId: type == TransactionType.transfer ? destinationWalletId : null,
        destinationAmountMinor: type == TransactionType.transfer ? destinationAmountMinor : null,
        destinationCurrencyCode: type == TransactionType.transfer
            ? destinationCurrencyCode?.trim().toUpperCase()
            : null,
        description: trimmedDescription == null || trimmedDescription.isEmpty ? null : trimmedDescription,
        note: trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
      );
      final dto = await _client.create(request);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<TransactionFailure, Transaction> update({
    required String id,
    required TransactionType type,
    required DateTime transactedAt,
    required String walletId,
    required int amountMinor,
    required String currencyCode,
    required int baseAmountMinor,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? categoryId,
    String? destinationWalletId,
    int? destinationAmountMinor,
    String? destinationCurrencyCode,
    String? description,
    String? note,
  }) {
    return safeCall(() async {
      final effectiveIncurredAt = (type == TransactionType.transfer || type.isDebtCashFlow)
          ? transactedAt
          : (incurredAt ?? transactedAt);
      final trimmedDescription = description?.trim();
      final trimmedNote = note?.trim();
      final request = TransactionUpdateRequestDto(
        type: encodeTransactionType(type),
        transactedAt: transactedAt.toUtc().toIso8601String(),
        incurredAt: effectiveIncurredAt.toUtc().toIso8601String(),
        walletId: walletId,
        amountMinor: amountMinor,
        currencyCode: currencyCode.trim().toUpperCase(),
        exchangeRate: exchangeRate,
        baseAmountMinor: baseAmountMinor,
        categoryId: type == TransactionType.transfer ? null : categoryId,
        destinationWalletId: type == TransactionType.transfer ? destinationWalletId : null,
        destinationAmountMinor: type == TransactionType.transfer ? destinationAmountMinor : null,
        destinationCurrencyCode: type == TransactionType.transfer
            ? destinationCurrencyCode?.trim().toUpperCase()
            : null,
        description: trimmedDescription == null || trimmedDescription.isEmpty ? null : trimmedDescription,
        note: trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
      );
      final dto = await _client.update(id: id, request: request);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<TransactionFailure, Unit> delete(String id) {
    return safeCall(() async {
      await _client.delete(id);
      return unit;
    });
  }

  @override
  TransactionFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException) {
      final message = error.message;
      if (message.contains(_archivedSourceWalletMessage) || message.contains(_archivedDestinationWalletMessage)) {
        return TransactionArchivedWalletFailure(debugMessage: error.toString());
      }
      if (message.contains(_archivedCategoryMessage)) {
        return TransactionArchivedCategoryFailure(debugMessage: error.toString());
      }
      if (_invalidAmountMarkers.any(message.contains)) {
        return TransactionInvalidAmountFailure(debugMessage: error.toString());
      }
      if (_invalidReferenceMarkers.any(message.contains)) {
        return TransactionInvalidReferenceFailure(debugMessage: error.toString());
      }
    }
    return TransactionDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
