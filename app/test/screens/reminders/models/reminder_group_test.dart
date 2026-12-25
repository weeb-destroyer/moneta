import 'package:app/screens/reminders/models/models.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 25, 10, 0);

  Reminder makeReminder({
    required String id,
    required DateTime remindAt,
    ReminderStatus status = ReminderStatus.pending,
  }) {
    return Reminder(
      id: id,
      ownerId: 'uid-1',
      title: 'Event $id',
      remindAt: remindAt,
      status: status,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('groupReminders', () {
    test('classifies overdue, today, upcomingSoon, later, and completed in order', () {
      final items = [
        makeReminder(id: 'later', remindAt: DateTime(2027, 1, 20)),
        makeReminder(id: 'overdue', remindAt: DateTime(2026, 12, 23)),
        makeReminder(id: 'completed', remindAt: DateTime(2026, 12, 20), status: ReminderStatus.completed),
        makeReminder(id: 'today', remindAt: DateTime(2026, 12, 25, 18, 0)),
        makeReminder(id: 'soon', remindAt: DateTime(2026, 12, 30)),
      ];

      final groups = groupReminders(items, now: now);

      expect(groups.map((g) => g.bucket).toList(), const [
        ReminderTimeBucket.overdue,
        ReminderTimeBucket.today,
        ReminderTimeBucket.upcomingSoon,
        ReminderTimeBucket.later,
        ReminderTimeBucket.completed,
      ]);
      expect(groups[0].reminders.single.id, 'overdue');
      expect(groups[1].reminders.single.id, 'today');
      expect(groups[2].reminders.single.id, 'soon');
      expect(groups[3].reminders.single.id, 'later');
      expect(groups[4].reminders.single.id, 'completed');
    });
  });

  group('ReminderFormDraft', () {
    test('rejects blank and overlong titles and returns trimmed result when valid', () {
      final blank = ReminderFormDraft(title: '   ', remindAt: now);
      expect(blank.isTitleEmpty, isTrue);
      expect(blank.toResult(), isNull);

      final tooLong = ReminderFormDraft(title: 'a' * 201, remindAt: now);
      expect(tooLong.isTitleTooLong, isTrue);
      expect(tooLong.toResult(), isNull);

      final valid = ReminderFormDraft(title: '  Netflix  ', remindAt: now, note: '  Plan  ');
      final result = valid.toResult();
      expect(result, isNotNull);
      expect(result!.title, 'Netflix');
      expect(result.note, 'Plan');
    });
  });
}
