import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import 'remote_client/reminder_api_client.dart';

/// Supabase-backed implementation of [ReminderRepository].
@Injectable(as: ReminderRepository)
class ReminderRepositoryImpl extends ReminderRepository {
  /// Remote Supabase API client for reminder operations.
  final ReminderApiClient _client;

  /// Marker messages returned when linking a reminder to an invalid or non-expense transaction.
  static const _invalidTransactionMarkers = [
    'Only expense transactions can have a reminder',
    'Transaction not found',
    'Transaction must belong to the same owner',
    'Cannot change reminder transaction_id',
  ];

  /// Creates a reminder repository backed by [_client].
  ReminderRepositoryImpl(this._client);

  @override
  TaskEither<ReminderFailure, List<Reminder>> getAll() {
    return safeCall(() async {
      final dtos = await _client.getAll();
      return dtos.map((dto) => dto.toDomain()).toList(growable: false);
    });
  }

  @override
  TaskEither<ReminderFailure, Reminder> create({
    required String title,
    required DateTime remindAt,
    String? transactionId,
    String? note,
  }) {
    return safeCall(() async {
      final dto = await _client.create(title: title, remindAt: remindAt, transactionId: transactionId, note: note);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<ReminderFailure, Reminder> update({
    required String id,
    required String title,
    required DateTime remindAt,
    ReminderStatus? status,
    String? note,
  }) {
    return safeCall(() async {
      final dto = await _client.update(id: id, title: title, remindAt: remindAt, status: status, note: note);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<ReminderFailure, Reminder> setStatus({required String id, required ReminderStatus status}) {
    return safeCall(() async {
      final dto = await _client.setStatus(id: id, status: status);
      return dto.toDomain();
    });
  }

  @override
  TaskEither<ReminderFailure, Unit> delete(String id) {
    return safeCall(() async {
      await _client.delete(id);
      return unit;
    });
  }

  @override
  ReminderFailure provideDefaultFailure(Object error) {
    if (error is DatabaseException && _invalidTransactionMarkers.any(error.message.contains)) {
      return ReminderInvalidTransactionFailure(debugMessage: error.toString());
    }
    return ReminderDefaultFailure(type: failureTypeFromError(error), debugMessage: error.toString());
  }
}
