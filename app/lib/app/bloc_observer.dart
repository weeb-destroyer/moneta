import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

/// Observes BLoC transitions and unhandled errors across the application.
class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      debugPrint('onChange(${bloc.runtimeType}, $change)');
    }
  }

  @override
  Future<void> onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) async {
    Logger.error(error.toString(), tag: bloc.runtimeType.toString(), error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
