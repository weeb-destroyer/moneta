// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:data/src/category/category_repository.dart' as _i781;
import 'package:data/src/category/remote_client/category_api_client.dart'
    as _i889;
import 'package:data/src/contact/contact_repository.dart' as _i501;
import 'package:data/src/contact/remote_client/contact_api_client.dart'
    as _i841;
import 'package:data/src/data.dart' as _i44;
import 'package:data/src/debt/debt_repository.dart' as _i208;
import 'package:data/src/debt/remote_client/debt_api_client.dart' as _i635;
import 'package:data/src/ledger/ledger_repository.dart' as _i410;
import 'package:data/src/ledger/remote_client/ledger_api_client.dart' as _i188;
import 'package:data/src/reminder/reminder_repository.dart' as _i314;
import 'package:data/src/reminder/remote_client/reminder_api_client.dart'
    as _i418;
import 'package:data/src/session/session_repository.dart' as _i665;
import 'package:data/src/settings/settings_repository.dart' as _i235;
import 'package:data/src/transaction/remote_client/transaction_api_client.dart'
    as _i179;
import 'package:data/src/transaction/transaction_repository.dart' as _i932;
import 'package:data/src/user/local_storage/user_manager.dart' as _i188;
import 'package:data/src/user/remote_client/user_api_client.dart' as _i873;
import 'package:data/src/user/user_repository.dart' as _i215;
import 'package:data/src/wallet/remote_client/wallet_api_client.dart' as _i907;
import 'package:data/src/wallet/wallet_repository.dart' as _i506;
import 'package:domain/domain.dart' as _i494;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:supabase_flutter/supabase_flutter.dart' as _i454;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final dataModule = _$DataModule();
    gh.singleton<_i558.FlutterSecureStorage>(() => dataModule.secureStorage());
    gh.lazySingleton<_i454.SupabaseClient>(() => dataModule.supabaseClient());
    gh.factory<_i188.UserManager>(
      () => _i188.UserManager(gh<_i558.FlutterSecureStorage>()),
    );
    gh.factory<_i494.SettingsRepository>(
      () => _i235.SettingsRepositoryImpl(gh<_i558.FlutterSecureStorage>()),
    );
    gh.factory<_i889.CategoryApiClient>(
      () => _i889.CategoryApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i841.ContactApiClient>(
      () => _i841.ContactApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i635.DebtApiClient>(
      () => _i635.DebtApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i188.LedgerApiClient>(
      () => _i188.LedgerApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i418.ReminderApiClient>(
      () => _i418.ReminderApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i179.TransactionApiClient>(
      () => _i179.TransactionApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i873.UserApiClient>(
      () => _i873.UserApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i907.WalletApiClient>(
      () => _i907.WalletApiClient(gh<_i454.SupabaseClient>()),
    );
    gh.lazySingleton<_i454.GoTrueClient>(
      () => dataModule.goTrueClient(gh<_i454.SupabaseClient>()),
    );
    gh.factory<_i494.LedgerRepository>(
      () => _i410.LedgerRepositoryImpl(gh<_i188.LedgerApiClient>()),
    );
    gh.factory<_i494.ContactRepository>(
      () => _i501.ContactRepositoryImpl(gh<_i841.ContactApiClient>()),
    );
    gh.factory<_i494.UserRepository>(
      () => _i215.UserRepositoryImpl(
        gh<_i873.UserApiClient>(),
        gh<_i188.UserManager>(),
      ),
    );
    gh.factory<_i494.TransactionRepository>(
      () => _i932.TransactionRepositoryImpl(gh<_i179.TransactionApiClient>()),
    );
    gh.factory<_i494.SessionRepository>(
      () => _i665.SessionRepositoryImpl(gh<_i454.GoTrueClient>()),
    );
    gh.factory<_i494.WalletRepository>(
      () => _i506.WalletRepositoryImpl(gh<_i907.WalletApiClient>()),
    );
    gh.factory<_i494.DebtRepository>(
      () => _i208.DebtRepositoryImpl(gh<_i635.DebtApiClient>()),
    );
    gh.factory<_i494.ReminderRepository>(
      () => _i314.ReminderRepositoryImpl(gh<_i418.ReminderApiClient>()),
    );
    gh.factory<_i494.CategoryRepository>(
      () => _i781.CategoryRepositoryImpl(gh<_i889.CategoryApiClient>()),
    );
    return this;
  }
}

class _$DataModule extends _i44.DataModule {}
