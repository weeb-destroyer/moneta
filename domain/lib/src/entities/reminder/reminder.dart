import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../base/base.dart';

part 'reminder.freezed.dart';
part 'reminder_failure.dart';
part 'reminder_repository.dart';

/// A scheduled event reminder owned by the signed-in user, optionally linked to an expense transaction.
@freezed
abstract class Reminder with _$Reminder {
  /// Creates a reminder entity.
  const factory Reminder({
    /// Unique reminder identifier (UUID).
    required String id,

    /// Firebase Auth UID of the user who owns this reminder.
    required String ownerId,

    /// Short human-readable title describing the event (for example a subscription renewal).
    required String title,

    /// Scheduled date and time when the event occurs or should be reminded.
    required DateTime remindAt,

    /// Current completion lifecycle status (`pending` or `completed`).
    required ReminderStatus status,

    /// Timestamp when the reminder was created.
    required DateTime createdAt,

    /// Timestamp when the reminder was last updated.
    required DateTime updatedAt,

    /// Optional identifier of the linked expense transaction (deleted automatically if the transaction is deleted).
    String? transactionId,

    /// Timestamp when the reminder was marked as completed, or `null` when pending.
    DateTime? completedAt,

    /// Optional free-form user note.
    String? note,

    /// Optional amount in minor units from the linked expense transaction.
    int? transactionAmountMinor,

    /// Optional ISO 4217 currency code from the linked expense transaction.
    String? transactionCurrencyCode,

    /// Optional category identifier from the linked expense transaction.
    String? transactionCategoryId,

    /// Optional ledger identifier from the linked expense transaction.
    String? transactionLedgerId,
  }) = _Reminder;
}
