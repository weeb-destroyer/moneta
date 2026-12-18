import 'dart:async';

import 'package:dependency_injection/dependency_injection.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/shared.dart';

import 'app/app.dart';
import 'app/bloc_observer.dart';
import 'di/injection.dart';
import 'firebase_options.dart';

/// Initializes app services before starting the application.
Future<void> main() async {
  Bloc.observer = AppBlocObserver();
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await config();
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      await DependencyInjection().init();

      FlutterError.onError = (FlutterErrorDetails details) {
        Logger.error(
          'Unhandled Flutter framework error',
          tag: 'App',
          error: details.exception,
          stackTrace: details.stack,
        );
        FlutterError.presentError(details);
      };

      PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
        Logger.error('Unhandled platform error', tag: 'App', error: error, stackTrace: stackTrace);
        return true;
      };
      runApp(const App());
    },
    (Object error, StackTrace stackTrace) {
      Logger.error('Unhandled zoned error', tag: 'App', error: error, stackTrace: stackTrace);
    },
  );
}
