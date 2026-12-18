import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../di/injection.dart';

/// Exposes the application-wide loading state to read-only consumers.
///
/// Global loading operations can only be started through
/// [GlobalLoadingBlocMixin]. Feature loading states remain independent.
@singleton
final class GlobalLoadingController extends ChangeNotifier {
  final Map<String, int> _activeEventTags = {};

  /// Whether at least one global loading operation is active.
  bool get isLoading => _activeEventTags.isNotEmpty;

  /// A snapshot of active BLoC event tags and their operation counts.
  Map<String, int> get activeEventTags => Map.unmodifiable(_activeEventTags);

  Future<T> _track<T>(String eventTag, Future<T> Function() action) async {
    _acquire(eventTag);
    try {
      return await action();
    } finally {
      _release(eventTag);
    }
  }

  void _acquire(String eventTag) {
    final count = (_activeEventTags[eventTag] ?? 0) + 1;
    _activeEventTags[eventTag] = count;
    notifyListeners();
    Logger.debug(
      'Acquired global loading for $eventTag (count: $count, active: ${_activeEventTags.keys.join(', ')}).',
      tag: 'GlobalLoading',
    );
  }

  void _release(String eventTag) {
    final currentCount = _activeEventTags[eventTag];
    if (currentCount == null) {
      return;
    }

    final remainingCount = currentCount - 1;
    if (remainingCount == 0) {
      _activeEventTags.remove(eventTag);
    } else {
      _activeEventTags[eventTag] = remainingCount;
    }
    notifyListeners();
    Logger.debug(
      'Released global loading for $eventTag '
      '(count: $remainingCount, active: ${_activeEventTags.keys.join(', ')}).',
      tag: 'GlobalLoading',
    );
  }
}

/// Gives a BLoC exclusive access to application-wide loading operations.
///
/// Event tags are generated as `BlocRuntimeType/EventRuntimeType`. Overlapping
/// events with the same tag are reference-counted independently.
mixin GlobalLoadingBlocMixin<Event, State> on Bloc<Event, State> {
  /// The  controller shared with the application overlay.
  final _globalLoadingController = getIt<GlobalLoadingController>();

  /// Runs [action] while the global overlay tracks [event].
  ///
  /// The event is released when [action] finishes, including when it throws.
  /// The result and any error from [action] are preserved.
  @protected
  Future<T> trackGlobalLoading<T>(Event event, Future<T> Function() action) {
    final eventTag = '$runtimeType/${event.runtimeType}';
    return _globalLoadingController._track(eventTag, action);
  }
}
