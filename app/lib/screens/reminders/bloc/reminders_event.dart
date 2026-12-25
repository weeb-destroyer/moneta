part of 'reminders_bloc.dart';

/// Events handled by [RemindersBloc].
@freezed
abstract class RemindersEvent with _$RemindersEvent {
  /// Loads all user-owned reminders on initial screen entry.
  const factory RemindersEvent.started() = _RemindersStarted;

  /// Reloads reminders from remote storage.
  const factory RemindersEvent.refreshed() = _RemindersRefreshed;

  /// Retries loading reminders after a failure.
  const factory RemindersEvent.retryRequested() = _RemindersRetryRequested;

  /// Updates the active status filter tab.
  const factory RemindersEvent.filterChanged(RemindersFilter filter) = _RemindersFilterChanged;

  /// Creates a new standalone reminder.
  const factory RemindersEvent.reminderCreated({required String title, required DateTime remindAt, String? note}) =
      _RemindersReminderCreated;

  /// Updates an existing reminder identified by [id].
  const factory RemindersEvent.reminderUpdated({
    required String id,
    required String title,
    required DateTime remindAt,
    String? note,
  }) = _RemindersReminderUpdated;

  /// Toggles the completion status of the reminder identified by [id].
  const factory RemindersEvent.reminderStatusToggled({required String id, required ReminderStatus status}) =
      _RemindersReminderStatusToggled;

  /// Permanently deletes the reminder identified by [id].
  const factory RemindersEvent.reminderDeleted(String id) = _RemindersReminderDeleted;
}
