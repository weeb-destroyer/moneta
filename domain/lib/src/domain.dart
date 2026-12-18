import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'domain.config.dart';

@InjectableInit()
Future<void> config() async {
  GetIt.instance.init();
}

class Domain {
  Future<void> init() async {
    await config();
  }
}
