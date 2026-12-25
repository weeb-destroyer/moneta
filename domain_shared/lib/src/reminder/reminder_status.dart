/// Lifecycle status of a scheduled event reminder.
enum ReminderStatus {
  /// Reminder is active and awaiting user action.
  pending,

  /// Reminder has been marked as completed by the user.
  completed,
}
