import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../base/base.dart';

part 'reminder_api_client.freezed.dart';
part 'reminder_api_client.g.dart';
part 'reminder_dto.dart';

/// Remote client for reading, creating, updating, and deleting event reminders in Supabase.
class ReminderApiClient extends RemoteClient {
  /// Supabase table storing user-owned event reminders.
  static const _remindersTable = 'reminders';

  /// PostgREST select projection embedding optional linked transaction details.
  static const _reminderSelect = '*, transactions(amount_minor, currency_code, category_id, ledger_id)';

  /// Primary key column identifying a reminder row.
  static const _idColumn = 'id';

  /// Optional foreign-key column referencing an expense transaction.
  static const _transactionIdColumn = 'transaction_id';

  /// Column storing the reminder title.
  static const _titleColumn = 'title';

  /// Column storing the scheduled reminder timestamp.
  static const _remindAtColumn = 'remind_at';

  /// Column storing the reminder lifecycle status.
  static const _statusColumn = 'status';

  /// Column storing the optional reminder note.
  static const _noteColumn = 'note';

  /// Creates a reminder API client backed by the shared Supabase [client].
  const ReminderApiClient(super.client);

  /// Returns all reminders owned by the signed-in user ordered chronologically by reminder date.
  Future<List<ReminderDto>> getAll() => run(() async {
    final rows = await client
        .from(_remindersTable)
        .select(_reminderSelect)
        .order(_remindAtColumn, ascending: true)
        .order(_idColumn, ascending: true);
    return rows.map(ReminderDto.fromJson).toList(growable: false);
  });

  /// Creates a new reminder row and returns the created DTO.
  Future<ReminderDto> create({
    required String title,
    required DateTime remindAt,
    String? transactionId,
    String? note,
  }) => run(() async {
    final payload = <String, dynamic>{
      _titleColumn: title.trim(),
      _remindAtColumn: remindAt.toUtc().toIso8601String(),
      if (transactionId != null && transactionId.trim().isNotEmpty) _transactionIdColumn: transactionId.trim(),
      _noteColumn: _normalizeOptional(note),
    };
    final row = await client.from(_remindersTable).insert(payload).select(_reminderSelect).single();
    return ReminderDto.fromJson(row);
  });

  /// Updates an existing reminder row identified by [id] and returns the updated DTO.
  Future<ReminderDto> update({
    required String id,
    required String title,
    required DateTime remindAt,
    ReminderStatus? status,
    String? note,
  }) => run(() async {
    final payload = <String, dynamic>{
      _titleColumn: title.trim(),
      _remindAtColumn: remindAt.toUtc().toIso8601String(),
      if (status != null) _statusColumn: encodeReminderStatus(status),
      _noteColumn: _normalizeOptional(note),
    };
    final row = await client.from(_remindersTable).update(payload).eq(_idColumn, id).select(_reminderSelect).single();
    return ReminderDto.fromJson(row);
  });

  /// Updates only the status of the reminder identified by [id] and returns the updated DTO.
  Future<ReminderDto> setStatus({required String id, required ReminderStatus status}) => run(() async {
    final row = await client
        .from(_remindersTable)
        .update(<String, dynamic>{_statusColumn: encodeReminderStatus(status)})
        .eq(_idColumn, id)
        .select(_reminderSelect)
        .single();
    return ReminderDto.fromJson(row);
  });

  /// Permanently deletes the reminder row identified by [id].
  Future<void> delete(String id) => run(() async {
    await client.from(_remindersTable).delete().eq(_idColumn, id);
  });
}

/// Trims an optional string and returns `null` when empty.
String? _normalizeOptional(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}
