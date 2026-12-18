import 'package:auto_route/auto_route.dart';
import 'package:injectable/injectable.dart';

import '../screens/home/home_screen.dart';
import '../screens/login/login_screen.dart';

part 'app_router.gr.dart';

/// App-wide router configuration.
@singleton
@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(path: '/login', page: LoginRoute.page, initial: true),
    AutoRoute(path: '/home', page: HomeRoute.page),
  ];
}
