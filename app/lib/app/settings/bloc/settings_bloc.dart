import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../base/base.dart';
part 'settings_event.dart';
part 'settings_state.dart';
part 'settings_bloc.freezed.dart';

/// Coordinates device language and appearance preferences.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  /// Creates a coordinator for persisted device preferences.
  SettingsBloc(this._repository) : super(const SettingsState()) {
    on<_Loaded>(_load);
    on<_LanguageChanged>(_change);
    on<_AppearanceChanged>(_changeAppearance);
  }

  /// Persistence boundary for the device preference.
  final SettingsRepository _repository;

  /// Restores device preferences before enabling selection.
  Future<void> _load(_Loaded event, Emitter<SettingsState> emit) async {
    if (state.isLoading || state.isSuccess) return;
    emit(state.copyWith(status: AppStatus.loading, error: null));
    final language = await _repository.readLanguage().run();
    final appearance = await _repository.readAppearance().run();
    emit(
      state.copyWith(
        language: language.getOrElse((_) => state.language),
        appearance: appearance.getOrElse((_) => state.appearance),
        status: language.isLeft() || appearance.isLeft() ? AppStatus.failure : AppStatus.success,
        error: language.fold(
          (failure) => failure.toAppError(),
          (_) => appearance.fold((failure) => failure.toAppError(), (_) => null),
        ),
      ),
    );
  }

  /// Applies a language only after persistence succeeds.
  Future<void> _change(_LanguageChanged event, Emitter<SettingsState> emit) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AppStatus.loading, error: null));
    final result = await _repository.saveLanguage(event.language).run();
    result.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (_) => emit(state.copyWith(status: AppStatus.success, language: event.language)),
    );
  }

  /// Applies appearance after persistence succeeds.
  Future<void> _changeAppearance(_AppearanceChanged event, Emitter<SettingsState> emit) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: AppStatus.loading, error: null));
    final result = await _repository.saveAppearance(event.appearance).run();
    result.fold(
      (failure) => emit(state.copyWith(status: AppStatus.failure, error: failure.toAppError())),
      (_) => emit(state.copyWith(status: AppStatus.success, appearance: event.appearance)),
    );
  }
}
