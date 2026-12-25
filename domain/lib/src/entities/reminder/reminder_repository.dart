part of 'reminder.dart';

/// Contract for reading, creating, updating, completing, and deleting user-owned event reminders.
abstract class ReminderRepository extends BaseRepository<ReminderFailure> {
  /// Returns all reminders owned by the signed-in user ordered chronologically by [Reminder.remindAt].
  TaskEither<ReminderFailure, List<Reminder>> getAll();

  /// Creates a new reminder and returns the persisted [Reminder].
  TaskEither<ReminderFailure, Reminder> create({
    required String title,
    required DateTime remindAt,
    String? transactionId,
    String? note,
  });

  /// Updates an existing reminder identified by [id] and returns the updated [Reminder].
  TaskEither<ReminderFailure, Reminder> update({
    required String id,
    required String title,
    required DateTime remindAt,
    ReminderStatus? status,
    String? note,
  });

  /// Updates only the lifecycle [status] of the reminder identified by [id].
  TaskEither<ReminderFailure, Reminder> setStatus({required String id, required ReminderStatus status});

  /// Permanently deletes the reminder identified by [id].
  TaskEither<ReminderFailure, Unit> delete(String id);
}
