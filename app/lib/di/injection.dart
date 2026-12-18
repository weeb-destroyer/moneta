import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'injection.config.dart';

/// Shared application dependency container.
final getIt = GetIt.instance;

/// Registers app-layer dependencies and configures global logging destinations.
@injectableInit
Future<void> config() async {
  getIt.init();

  Logger.init(
    debugService: getIt.isRegistered<DebugLoggingService>() ? getIt<DebugLoggingService>() : null,
    infoService: getIt.isRegistered<InfoLoggingService>() ? getIt<InfoLoggingService>() : null,
    warningService: getIt.isRegistered<WarningLoggingService>() ? getIt<WarningLoggingService>() : null,
    errorService: getIt.isRegistered<ErrorLoggingService>() ? getIt<ErrorLoggingService>() : null,
    printer: kDebugMode ? (message) => debugPrint(message) : null,
  );
}
