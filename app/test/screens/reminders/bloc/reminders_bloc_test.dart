import 'package:app/base/base.dart';
import 'package:app/screens/reminders/bloc/reminders_bloc.dart';
import 'package:app/screens/reminders/models/models.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  final now = DateTime.utc(2026, 12, 25);
  final pendingReminder = Reminder(
    id: 'rem-1',
    ownerId: 'uid-1',
    transactionId: 'tx-1',
    title: 'Netflix renewal',
    remindAt: DateTime.utc(2027, 1, 25),
    status: ReminderStatus.pending,
    createdAt: now,
    updatedAt: now,
    transactionAmountMinor: 260000,
    transactionCurrencyCode: 'VND',
  );
  final completedReminder = Reminder(
    id: 'rem-2',
    ownerId: 'uid-1',
    title: 'Domain renewal',
    remindAt: DateTime.utc(2026, 12, 20),
    status: ReminderStatus.completed,
    completedAt: now,
    createdAt: now,
    updatedAt: now,
  );

  late MockReminderRepository reminderRepo;

  setUp(() {
    reminderRepo = MockReminderRepository();
  });

  group('RemindersBloc', () {
    blocTest<RemindersBloc, RemindersState>(
      'emits loading then success on started',
      build: () {
        when(reminderRepo.getAll()).thenReturn(TaskEither.right([pendingReminder, completedReminder]));
        return RemindersBloc(reminderRepo);
      },
      act: (bloc) => bloc.add(const RemindersEvent.started()),
      expect: () => [
        const RemindersState(status: AppStatus.loading, activeOperation: RemindersOperation.load),
        RemindersState(
          status: AppStatus.success,
          activeOperation: RemindersOperation.load,
          reminders: [completedReminder, pendingReminder],
        ),
      ],
    );

    blocTest<RemindersBloc, RemindersState>(
      'emits loading then failure and clears stale error on retry',
      build: () {
        var calls = 0;
        when(reminderRepo.getAll()).thenAnswer((_) {
          calls++;
          if (calls == 1) {
            return TaskEither.left(const ReminderDefaultFailure(type: FailureType.network));
          }
          return TaskEither.right([pendingReminder]);
        });
        return RemindersBloc(reminderRepo);
      },
      act: (bloc) async {
        bloc.add(const RemindersEvent.started());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const RemindersEvent.retryRequested());
      },
      expect: () => [
        const RemindersState(status: AppStatus.loading, activeOperation: RemindersOperation.load),
        RemindersState(
          status: AppStatus.failure,
          activeOperation: RemindersOperation.load,
          error: const ReminderDefaultFailure(type: FailureType.network).toAppError(),
        ),
        const RemindersState(status: AppStatus.loading, activeOperation: RemindersOperation.load, error: null),
        RemindersState(
          status: AppStatus.success,
          activeOperation: RemindersOperation.load,
          reminders: [pendingReminder],
        ),
      ],
    );

    blocTest<RemindersBloc, RemindersState>(
      'filters reminders when filterChanged is dispatched',
      build: () => RemindersBloc(reminderRepo),
      seed: () => RemindersState(status: AppStatus.success, reminders: [completedReminder, pendingReminder]),
      act: (bloc) {
        bloc.add(const RemindersEvent.filterChanged(RemindersFilter.completed));
        bloc.add(const RemindersEvent.filterChanged(RemindersFilter.all));
      },
      expect: () => [
        RemindersState(
          status: AppStatus.success,
          reminders: [completedReminder, pendingReminder],
          filter: RemindersFilter.completed,
        ),
        RemindersState(
          status: AppStatus.success,
          reminders: [completedReminder, pendingReminder],
          filter: RemindersFilter.all,
        ),
      ],
    );

    blocTest<RemindersBloc, RemindersState>(
      'toggles reminder status and updates list in state',
      build: () {
        final toggled = pendingReminder.copyWith(status: ReminderStatus.completed, completedAt: now);
        when(
          reminderRepo.setStatus(id: pendingReminder.id, status: ReminderStatus.completed),
        ).thenReturn(TaskEither.right(toggled));
        return RemindersBloc(reminderRepo);
      },
      seed: () => RemindersState(status: AppStatus.success, reminders: [pendingReminder]),
      act: (bloc) =>
          bloc.add(RemindersEvent.reminderStatusToggled(id: pendingReminder.id, status: ReminderStatus.completed)),
      expect: () => [
        RemindersState(
          status: AppStatus.loading,
          activeOperation: RemindersOperation.toggleStatus,
          reminders: [pendingReminder],
        ),
        RemindersState(
          status: AppStatus.success,
          activeOperation: RemindersOperation.toggleStatus,
          reminders: [pendingReminder.copyWith(status: ReminderStatus.completed, completedAt: now)],
        ),
      ],
    );

    blocTest<RemindersBloc, RemindersState>(
      'deletes reminder and removes it from state',
      build: () {
        when(reminderRepo.delete(pendingReminder.id)).thenReturn(TaskEither.right(unit));
        return RemindersBloc(reminderRepo);
      },
      seed: () => RemindersState(status: AppStatus.success, reminders: [pendingReminder]),
      act: (bloc) => bloc.add(RemindersEvent.reminderDeleted(pendingReminder.id)),
      expect: () => [
        RemindersState(
          status: AppStatus.loading,
          activeOperation: RemindersOperation.deleteReminder,
          reminders: [pendingReminder],
        ),
        const RemindersState(
          status: AppStatus.success,
          activeOperation: RemindersOperation.deleteReminder,
          reminders: [],
        ),
      ],
    );
  });
}
