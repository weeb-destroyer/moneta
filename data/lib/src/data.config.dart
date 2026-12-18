// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:data/src/data.dart' as _i44;
import 'package:data/src/session/session_repository.dart' as _i665;
import 'package:data/src/settings/settings_repository.dart' as _i235;
import 'package:data/src/user/local_storage/user_manager.dart' as _i188;
import 'package:data/src/user/remote_client/user_api_client.dart' as _i873;
import 'package:data/src/user/user_repository.dart' as _i215;
import 'package:domain/domain.dart' as _i494;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:supabase/supabase.dart' as _i590;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final dataModule = _$DataModule();
    gh.singleton<_i558.FlutterSecureStorage>(() => dataModule.secureStorage());
    gh.lazySingleton<_i59.FirebaseAuth>(() => dataModule.firebaseAuth());
    gh.factory<_i188.UserManager>(
      () => _i188.UserManager(gh<_i558.FlutterSecureStorage>()),
    );
    gh.factory<_i494.SettingsRepository>(
      () => _i235.SettingsRepositoryImpl(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i590.SupabaseClient>(
      () => dataModule.supabaseClient(gh<_i59.FirebaseAuth>()),
    );
    gh.factory<_i494.SessionRepository>(
      () => _i665.SessionRepositoryImpl(gh<_i59.FirebaseAuth>()),
    );
    gh.factory<_i873.UserApiClient>(
      () => _i873.UserApiClient(gh<_i590.SupabaseClient>()),
    );
    gh.factory<_i494.UserRepository>(
      () => _i215.UserRepositoryImpl(
        gh<_i873.UserApiClient>(),
        gh<_i188.UserManager>(),
      ),
    );
    return this;
  }
}

class _$DataModule extends _i44.DataModule {}
