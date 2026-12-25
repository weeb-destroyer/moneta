/// Filter tab controlling which reminders are visible on the Reminders screen.
enum RemindersFilter {
  /// Only active (`pending`) reminders, including overdue and upcoming items.
  pending,

  /// Only completed reminders.
  completed,

  /// Both pending and completed reminders.
  all,
}
