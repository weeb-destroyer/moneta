import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Makes missed pointer targets fail widget tests, including PR validation runs.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  WidgetController.hitTestWarningShouldBeFatal = true;
  await testMain();
}
