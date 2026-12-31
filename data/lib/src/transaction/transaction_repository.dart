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

  /// Marker message returned when modifying or deleting a split bill that already has recorded settlements.
  static const _splitSettledMessage = 'already has recorded settlements';

  /// Marker messages returned when referenced wallets, categories, or shape rules are invalid.
  static const _invalidReferenceMarkers = [
    'not found',
    'must belong to the same ledger',
    'must match source wallet currency_code',
    'must match destination wallet currency_code',
    'must match transaction type',
    'transactions_shape_valid',
    'Cannot directly delete a transaction linked to a debt',
    'Cannot directly delete a split bill expense',
    'Duplicate contact in split participants',
    'Cannot split a bill with an archived contact',
    'At least one split participant is required',
  ];

  /// Marker messages returned when amount or exchange-rate validation fails.
  static const _invalidAmountMarkers = [
    'transactions_amount_positive',
    'transactions_base_amount_positive',
    'transactions_exchange_rate_positive',
    'exchange_rate must be 1',
    'exchange_rate must be positive',
    'base_amount_minor must equal',
    'base_amount_minor must be positive',
    'destination_amount_minor must equal',
    'amount_minor must be positive',
  ];

  /// Creates a transaction repository backed by [_client].
  TransactionRepositoryImpl(this._client);

  @override
  TaskEither<TransactionFailure, List<Transaction>> getAll({
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
    String? searchQuery,
    String? walletId,
    List<String>? categoryIds,
  }) {
    return safeCall(() async {
      final trimmedQuery = searchQuery?.trim();
      final effectiveQuery = (trimmedQuery == null || trimmedQuery.isEmpty) ? null : trimmedQuery;
      final trimmedWalletId = walletId?.trim();
      final effectiveWalletId = (trimmedWalletId == null || trimmedWalletId.isEmpty) ? null : trimmedWalletId;
      final normalizedCategoryIds = categoryIds
          ?.map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList(growable: false);
      final effectiveCategoryIds = (normalizedCategoryIds == null || normalizedCategoryIds.isEmpty)
          ? null
          : normalizedCategoryIds;
      final dtos = await _client.getAll(
        startAt: startAt,
        endAt: endAt,
        dateBasis: dateBasis,
        searchQuery: effectiveQuery,
        walletId: effectiveWalletId,
        categoryIds: effectiveCategoryIds,
      );
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<TransactionFailure, List<Transaction>> getByLedgerId({
    required String ledgerId,
    required DateTime startAt,
    required DateTime endAt,
    TransactionDateBasis dateBasis = TransactionDateBasis.transactedAt,
    String? searchQuery,
    String? walletId,
    List<String>? categoryIds,
  }) {
    return safeCall(() async {
      final trimmedQuery = searchQuery?.trim();
      final effectiveQuery = (trimmedQuery == null || trimmedQuery.isEmpty) ? null : trimmedQuery;
      final trimmedWalletId = walletId?.trim();
      final effectiveWalletId = (trimmedWalletId == null || trimmedWalletId.isEmpty) ? null : trimmedWalletId;
      final normalizedCategoryIds = categoryIds
          ?.map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList(growable: false);
      final effectiveCategoryIds = (normalizedCategoryIds == null || normalizedCategoryIds.isEmpty)
          ? null
          : normalizedCategoryIds;
      final dtos = await _client.getByLedgerId(
        ledgerId: ledgerId,
        startAt: startAt,
        endAt: endAt,
        dateBasis: dateBasis,
        searchQuery: effectiveQuery,
        walletId: effectiveWalletId,
        categoryIds: effectiveCategoryIds,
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
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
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
      final normalizedContacts = _normalizeTagContactIds(type, contactIds);
      if (normalizedContacts.isNotEmpty) {
        await _client.setTransactionContacts(transactionId: dto.id, contactIds: normalizedContacts);
      }
      final effectiveReminder = _normalizeReminder(type: type, reminderAt: reminderAt, reminderTitle: reminderTitle);
      if (effectiveReminder != null) {
        await _client.setTransactionReminder(
          transactionId: dto.id,
          remindAt: effectiveReminder.remindAt,
          title: effectiveReminder.title,
        );
      }
      return dto.toDomain().copyWith(
        contactIds: normalizedContacts,
        reminderAt: effectiveReminder?.remindAt,
        reminderTitle: effectiveReminder?.title,
        reminderStatus: effectiveReminder != null ? ReminderStatus.pending : null,
      );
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
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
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
      final normalizedContacts = _normalizeTagContactIds(type, contactIds);
      if (normalizedContacts.isNotEmpty || dto.contactIds.isNotEmpty) {
        await _client.setTransactionContacts(transactionId: dto.id, contactIds: normalizedContacts);
      }
      final effectiveReminder = _normalizeReminder(type: type, reminderAt: reminderAt, reminderTitle: reminderTitle);
      if (effectiveReminder != null || dto.reminder != null) {
        await _client.setTransactionReminder(
          transactionId: dto.id,
          remindAt: effectiveReminder?.remindAt,
          title: effectiveReminder?.title,
        );
      }
      final nextReminderStatus = effectiveReminder == null
          ? null
          : (dto.reminder?.remindAt == effectiveReminder.remindAt ? dto.reminder!.status : ReminderStatus.pending);
      return dto.toDomain().copyWith(
        contactIds: normalizedContacts,
        reminderAt: effectiveReminder?.remindAt,
        reminderTitle: effectiveReminder?.title,
        reminderStatus: nextReminderStatus,
      );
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
  TaskEither<TransactionFailure, List<SplitExpenseParticipant>> getSplitParticipants(String transactionId) {
    return safeCall(() async {
      final dtos = await _client.getSplitParticipants(transactionId);
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<TransactionFailure, Transaction> createSplitExpense({
    required String ledgerId,
    required DateTime transactedAt,
    required String walletId,
    required String categoryId,
    required int myAmountMinor,
    required String currencyCode,
    required int baseMyAmountMinor,
    required String title,
    required List<SplitExpenseShareInput> splits,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? description,
    String? note,
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
  }) {
    return safeCall(() async {
      final trimmedDescription = description?.trim();
      final trimmedNote = note?.trim();
      final dto = await _client.createSplitExpense(
        ledgerId: ledgerId,
        walletId: walletId,
        categoryId: categoryId,
        transactedAt: transactedAt,
        incurredAt: incurredAt ?? transactedAt,
        myAmountMinor: myAmountMinor,
        currencyCode: currencyCode.trim().toUpperCase(),
        exchangeRate: exchangeRate,
        baseMyAmountMinor: baseMyAmountMinor,
        title: title.trim(),
        description: trimmedDescription == null || trimmedDescription.isEmpty ? null : trimmedDescription,
        note: trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
        splits: [
          for (final share in splits)
            <String, dynamic>{
              'contact_id': share.contactId,
              'amount_minor': share.amountMinor,
              'base_amount_minor': share.baseAmountMinor,
            },
        ],
      );
      final normalizedContacts = _normalizeTagContactIds(TransactionType.expense, contactIds);
      if (normalizedContacts.isNotEmpty) {
        await _client.setTransactionContacts(transactionId: dto.id, contactIds: normalizedContacts);
      }
      final effectiveReminder = _normalizeReminder(
        type: TransactionType.expense,
        reminderAt: reminderAt,
        reminderTitle: reminderTitle,
      );
      if (effectiveReminder != null) {
        await _client.setTransactionReminder(
          transactionId: dto.id,
          remindAt: effectiveReminder.remindAt,
          title: effectiveReminder.title,
        );
      }
      return dto.toDomain().copyWith(
        contactIds: normalizedContacts,
        reminderAt: effectiveReminder?.remindAt,
        reminderTitle: effectiveReminder?.title,
        reminderStatus: effectiveReminder != null ? ReminderStatus.pending : null,
      );
    });
  }

  @override
  TaskEither<TransactionFailure, Transaction> updateSplitExpense({
    required String id,
    required DateTime transactedAt,
    required String walletId,
    required String categoryId,
    required int myAmountMinor,
    required String currencyCode,
    required int baseMyAmountMinor,
    required List<SplitExpenseShareInput> splits,
    DateTime? incurredAt,
    double exchangeRate = 1.0,
    String? title,
    String? description,
    String? note,
    List<String> contactIds = const <String>[],
    DateTime? reminderAt,
    String? reminderTitle,
  }) {
    return safeCall(() async {
      final trimmedTitle = title?.trim();
      final trimmedDescription = description?.trim();
      final trimmedNote = note?.trim();
      final dto = await _client.updateSplitExpense(
        id: id,
        walletId: walletId,
        categoryId: categoryId,
        transactedAt: transactedAt,
        incurredAt: incurredAt ?? transactedAt,
        myAmountMinor: myAmountMinor,
        currencyCode: currencyCode.trim().toUpperCase(),
        exchangeRate: exchangeRate,
        baseMyAmountMinor: baseMyAmountMinor,
        title: trimmedTitle == null || trimmedTitle.isEmpty ? null : trimmedTitle,
        description: trimmedDescription == null || trimmedDescription.isEmpty ? null : trimmedDescription,
        note: trimmedNote == null || trimmedNote.isEmpty ? null : trimmedNote,
        splits: [
          for (final share in splits)
            <String, dynamic>{
              'contact_id': share.contactId,
              'amount_minor': share.amountMinor,
              'base_amount_minor': share.baseAmountMinor,
            },
        ],
      );
      final normalizedContacts = _normalizeTagContactIds(TransactionType.expense, contactIds);
      if (normalizedContacts.isNotEmpty || dto.contactIds.isNotEmpty) {
        await _client.setTransactionContacts(transactionId: dto.id, contactIds: normalizedContacts);
      }
      final effectiveReminder = _normalizeReminder(
        type: TransactionType.expense,
        reminderAt: reminderAt,
        reminderTitle: reminderTitle,
      );
      if (effectiveReminder != null || dto.reminder != null) {
        await _client.setTransactionReminder(
          transactionId: dto.id,
          remindAt: effectiveReminder?.remindAt,
          title: effectiveReminder?.title,
        );
      }
      final nextReminderStatus = effectiveReminder == null
          ? null
          : (dto.reminder?.remindAt == effectiveReminder.remindAt ? dto.reminder!.status : ReminderStatus.pending);
      return dto.toDomain().copyWith(
        contactIds: normalizedContacts,
        reminderAt: effectiveReminder?.remindAt,
        reminderTitle: effectiveReminder?.title,
        reminderStatus: nextReminderStatus,
      );
    });
  }

  /// Normalizes an optional reminder payload, returning `null` for non-expense transactions or unset dates.
  ({DateTime remindAt, String title})? _normalizeReminder({
    required TransactionType type,
    required DateTime? reminderAt,
    required String? reminderTitle,
  }) {
    if (type != TransactionType.expense || reminderAt == null) return null;
    final trimmedTitle = reminderTitle?.trim();
    if (trimmedTitle == null || trimmedTitle.isEmpty) return null;
    return (remindAt: reminderAt, title: trimmedTitle);
  }

  /// Normalizes and deduplicates tagged contact IDs, returning empty for non-taggable transaction types.
  List<String> _normalizeTagContactIds(TransactionType type, List<String> contactIds) {
    if (type != TransactionType.expense && type != TransactionType.income) {
      return const <String>[];
    }
    return contactIds.map((id) => id.trim()).where((id) => id.isNotEmpty).toSet().toList(growable: false);
  }

  @override
  TaskEither<TransactionFailure, Unit> deleteSplitExpense(String transactionId) {
    return safeCall(() async {
      await _client.deleteSplitExpense(transactionId);
      return unit;
    });
  }

  @override
  TaskEither<TransactionFailure, int> importTransactions(List<TransactionImportItem> items) {
    return safeCall(() async {
      if (items.isEmpty) return 0;
      final payload = <Map<String, dynamic>>[
        for (final item in items)
          <String, dynamic>{
            'ledger_id': item.ledgerId,
            'type': encodeTransactionType(item.type),
            'transacted_at': item.transactedAt.toUtc().toIso8601String(),
            'incurred_at': item.incurredAt.toUtc().toIso8601String(),
            'wallet_id': item.walletId,
            'amount_minor': item.amountMinor,
            'currency_code': item.currencyCode.trim().toUpperCase(),
            'base_amount_minor': item.baseAmountMinor,
            'category_id': item.categoryId,
            if (item.description != null && item.description!.trim().isNotEmpty)
              'description': item.description!.trim(),
            if (item.note != null && item.note!.trim().isNotEmpty) 'note': item.note!.trim(),
            if (_normalizeTagContactIds(item.type, item.contactIds).isNotEmpty)
              'contact_ids': _normalizeTagContactIds(item.type, item.contactIds),
          },
      ];
      return _client.importTransactions(payload);
    });
  }

  @override
  TransactionFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException) {
      final message = error.message;
      if (message.contains(_splitSettledMessage)) {
        return TransactionSplitSettledFailure(debugMessage: error.toString());
      }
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
