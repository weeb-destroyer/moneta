import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';

/// Time-based display bucket used to group reminders on the Reminders screen.
enum ReminderTimeBucket {
  /// Pending reminders whose calendar date is before today.
  overdue,

  /// Pending reminders scheduled for today.
  today,

  /// Pending reminders scheduled within the next 7 calendar days (1..7 days ahead).
  upcomingSoon,

  /// Pending reminders scheduled more than 7 calendar days ahead.
  later,

  /// Completed reminders.
  completed,
}

/// A named timeline group of reminders sharing the same [bucket].
class ReminderGroup {
  /// Creates a timeline reminder group.
  const ReminderGroup({required this.bucket, required this.reminders});

  /// Time bucket classifying all items in [reminders].
  final ReminderTimeBucket bucket;

  /// Reminders belonging to [bucket], ordered chronologically.
  final List<Reminder> reminders;
}

/// Number of calendar days ahead included in [ReminderTimeBucket.upcomingSoon].
const int upcomingSoonDaysWindow = 7;

/// Computes whole local calendar days from [now] to [target] (`< 0` overdue, `0` today, `> 0` upcoming).
int reminderDayOffset(DateTime target, {required DateTime now}) {
  final today = DateTime(now.year, now.month, now.day);
  final localTarget = target.toLocal();
  final targetDay = DateTime(localTarget.year, localTarget.month, localTarget.day);
  return targetDay.difference(today).inDays;
}

/// Classifies [reminder] into its [ReminderTimeBucket] relative to [now].
ReminderTimeBucket classifyReminderBucket(Reminder reminder, {required DateTime now}) {
  if (reminder.status == ReminderStatus.completed) {
    return ReminderTimeBucket.completed;
  }
  final offset = reminderDayOffset(reminder.remindAt, now: now);
  if (offset < 0) return ReminderTimeBucket.overdue;
  if (offset == 0) return ReminderTimeBucket.today;
  if (offset <= upcomingSoonDaysWindow) return ReminderTimeBucket.upcomingSoon;
  return ReminderTimeBucket.later;
}

/// Groups [reminders] into non-empty ordered [ReminderGroup] sections relative to [now].
List<ReminderGroup> groupReminders(List<Reminder> reminders, {required DateTime now}) {
  final buckets = <ReminderTimeBucket, List<Reminder>>{
    for (final bucket in ReminderTimeBucket.values) bucket: <Reminder>[],
  };

  for (final reminder in reminders) {
    buckets[classifyReminderBucket(reminder, now: now)]!.add(reminder);
  }

  for (final entry in buckets.entries) {
    if (entry.key == ReminderTimeBucket.completed) {
      entry.value.sort((a, b) => b.remindAt.compareTo(a.remindAt));
    } else {
      entry.value.sort((a, b) => a.remindAt.compareTo(b.remindAt));
    }
  }

  return [
    for (final bucket in ReminderTimeBucket.values)
      if (buckets[bucket]!.isNotEmpty)
        ReminderGroup(bucket: bucket, reminders: List<Reminder>.unmodifiable(buckets[bucket]!)),
  ];
}
