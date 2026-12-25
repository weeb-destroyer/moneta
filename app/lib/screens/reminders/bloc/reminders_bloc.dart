import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base.dart';
import '../models/models.dart';

part 'reminders_event.dart';
part 'reminders_state.dart';
part 'reminders_bloc.freezed.dart';

/// Manages loading, filtering, creating, updating, completing, and deleting user-owned event reminders.
@injectable
class RemindersBloc extends Bloc<RemindersEvent, RemindersState> {
  /// Repository for reading and mutating event reminders.
  final ReminderRepository _reminderRepository;

  /// Creates the reminders BLoC.
  RemindersBloc(this._reminderRepository) : super(const RemindersState()) {
    on<_RemindersStarted>(_onStarted);
    on<_RemindersRefreshed>(_onRefreshed);
    on<_RemindersRetryRequested>(_onRetryRequested);
    on<_RemindersFilterChanged>(_onFilterChanged);
    on<_RemindersReminderCreated>(_onReminderCreated);
    on<_RemindersReminderUpdated>(_onReminderUpdated);
    on<_RemindersReminderStatusToggled>(_onReminderStatusToggled);
    on<_RemindersReminderDeleted>(_onReminderDeleted);
  }

  /// Loads all reminders on initial entry.
  Future<void> _onStarted(_RemindersStarted event, Emitter<RemindersState> emit) async {
    if (state.isLoading) return;
    await _loadReminders(emit);
  }

  /// Reloads all reminders.
  Future<void> _onRefreshed(_RemindersRefreshed event, Emitter<RemindersState> emit) async {
    if (state.isLoading) return;
    await _loadReminders(emit);
  }

  /// Retries loading reminders after a failure.
  Future<void> _onRetryRequested(_RemindersRetryRequested event, Emitter<RemindersState> emit) async {
    if (state.isLoading) return;
    await _loadReminders(emit);
  }

  /// Switches the active status filter tab.
  void _onFilterChanged(_RemindersFilterChanged event, Emitter<RemindersState> emit) {
    if (state.filter == event.filter) return;
    emit(state.copyWith(filter: event.filter));
  }

  /// Creates a new standalone reminder and appends it in chronological order.
  Future<void> _onReminderCreated(_RemindersReminderCreated event, Emitter<RemindersState> emit) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AppStatus.loading, activeOperation: RemindersOperation.createReminder, error: null));

    final result = await _reminderRepository
        .create(title: event.title, remindAt: event.remindAt, note: event.note)
        .run();

    result.fold((failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())), (created) {
      final next = _sortedReminders([...state.reminders, created]);
      emit(state.copyWith(status: AppStatus.success, error: null, reminders: next));
    });
  }

  /// Updates an existing reminder and replaces it in state.
  Future<void> _onReminderUpdated(_RemindersReminderUpdated event, Emitter<RemindersState> emit) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AppStatus.loading, activeOperation: RemindersOperation.updateReminder, error: null));

    final result = await _reminderRepository
        .update(id: event.id, title: event.title, remindAt: event.remindAt, note: event.note)
        .run();

    result.fold((failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())), (updated) {
      final next = _sortedReminders([
        for (final item in state.reminders)
          if (item.id == updated.id) updated else item,
      ]);
      emit(state.copyWith(status: AppStatus.success, error: null, reminders: next));
    });
  }

  /// Toggles the completion status of a reminder and updates it in state.
  Future<void> _onReminderStatusToggled(_RemindersReminderStatusToggled event, Emitter<RemindersState> emit) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AppStatus.loading, activeOperation: RemindersOperation.toggleStatus, error: null));

    final result = await _reminderRepository.setStatus(id: event.id, status: event.status).run();

    result.fold((failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())), (updated) {
      final next = _sortedReminders([
        for (final item in state.reminders)
          if (item.id == updated.id) updated else item,
      ]);
      emit(state.copyWith(status: AppStatus.success, error: null, reminders: next));
    });
  }

  /// Permanently deletes a reminder and removes it from state.
  Future<void> _onReminderDeleted(_RemindersReminderDeleted event, Emitter<RemindersState> emit) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AppStatus.loading, activeOperation: RemindersOperation.deleteReminder, error: null));

    final result = await _reminderRepository.delete(event.id).run();

    result.fold((failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())), (_) {
      final next = state.reminders.where((item) => item.id != event.id).toList(growable: false);
      emit(state.copyWith(status: AppStatus.success, error: null, reminders: next));
    });
  }

  /// Loads all reminders from [_reminderRepository].
  Future<void> _loadReminders(Emitter<RemindersState> emit) async {
    emit(state.copyWith(status: AppStatus.loading, activeOperation: RemindersOperation.load, error: null));
    final result = await _reminderRepository.getAll().run();
    result.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (reminders) =>
          emit(state.copyWith(status: AppStatus.success, error: null, reminders: _sortedReminders(reminders))),
    );
  }

  /// Returns [items] sorted chronologically by [Reminder.remindAt] ascending.
  List<Reminder> _sortedReminders(List<Reminder> items) {
    final copy = List<Reminder>.from(items);
    copy.sort((a, b) {
      final dateCmp = a.remindAt.compareTo(b.remindAt);
      if (dateCmp != 0) return dateCmp;
      return a.id.compareTo(b.id);
    });
    return List<Reminder>.unmodifiable(copy);
  }
}
