part of 'reminders_bloc.dart';

/// Asynchronous operation currently executing in [RemindersBloc].
enum RemindersOperation {
  /// Loading or refreshing the reminder list.
  load,

  /// Creating a new reminder.
  createReminder,

  /// Updating an existing reminder.
  updateReminder,

  /// Toggling a reminder's completion status.
  toggleStatus,

  /// Deleting a reminder.
  deleteReminder,
}

/// Presentation state for the Reminders screen.
@freezed
abstract class RemindersState with _$RemindersState, AppStatusMixin {
  const RemindersState._();

  /// Creates the reminders presentation state.
  const factory RemindersState({
    /// Status of the most recent asynchronous operation.
    @Default(AppStatus.initial) AppStatus status,

    /// Presentation error emitted by the most recent failed operation.
    AppError? error,

    /// Operation currently executing or most recently attempted.
    RemindersOperation? activeOperation,

    /// All reminders owned by the signed-in user.
    @Default(<Reminder>[]) List<Reminder> reminders,

    /// Active status filter tab.
    @Default(RemindersFilter.pending) RemindersFilter filter,
  }) = _RemindersState;

  /// Reminders matching [filter].
  List<Reminder> get filteredReminders {
    return switch (filter) {
      RemindersFilter.pending => reminders.where((r) => r.status == ReminderStatus.pending).toList(growable: false),
      RemindersFilter.completed => reminders.where((r) => r.status == ReminderStatus.completed).toList(growable: false),
      RemindersFilter.all => reminders,
    };
  }

  /// Total count of active (`pending`) reminders.
  int get pendingCount => reminders.where((r) => r.status == ReminderStatus.pending).length;

  /// Count of pending reminders whose date is strictly before today.
  int overdueCount(DateTime now) =>
      reminders.where((r) => r.status == ReminderStatus.pending && reminderDayOffset(r.remindAt, now: now) < 0).length;

  /// Count of pending reminders scheduled from today through the next 7 calendar days.
  int upcomingSoonCount(DateTime now) => reminders.where((r) {
    if (r.status != ReminderStatus.pending) return false;
    final offset = reminderDayOffset(r.remindAt, now: now);
    return offset >= 0 && offset <= upcomingSoonDaysWindow;
  }).length;

  /// Whether a write mutation is currently in progress.
  bool get isMutating =>
      isLoading &&
      (activeOperation == RemindersOperation.createReminder ||
          activeOperation == RemindersOperation.updateReminder ||
          activeOperation == RemindersOperation.toggleStatus ||
          activeOperation == RemindersOperation.deleteReminder);
}
