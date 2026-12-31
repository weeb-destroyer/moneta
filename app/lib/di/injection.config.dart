// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:app/app/bloc/app_bloc.dart' as _i356;
import 'package:app/app/settings/bloc/settings_bloc.dart' as _i398;
import 'package:app/base/global_loading_controller.dart' as _i838;
import 'package:app/navigation/app_router.dart' as _i618;
import 'package:app/screens/home/bloc/home_bloc.dart' as _i94;
import 'package:app/screens/ledger/bloc/ledger_bloc.dart' as _i978;
import 'package:app/screens/ledger/import/bloc/csv_import_bloc.dart' as _i1055;
import 'package:app/screens/loans/bloc/loans_bloc.dart' as _i860;
import 'package:app/screens/login/bloc/login_bloc.dart' as _i563;
import 'package:app/screens/reminders/bloc/reminders_bloc.dart' as _i160;
import 'package:app/screens/reports/bloc/reports_bloc.dart' as _i134;
import 'package:app/screens/workspace_settings/bloc/workspace_settings_bloc.dart'
    as _i797;
import 'package:domain/domain.dart' as _i494;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.singleton<_i838.GlobalLoadingController>(
      () => _i838.GlobalLoadingController(),
    );
    gh.singleton<_i618.AppRouter>(() => _i618.AppRouter());
    gh.factory<_i356.AppBloc>(
      () => _i356.AppBloc(gh<_i494.SessionRepository>()),
    );
    gh.factory<_i94.HomeBloc>(
      () => _i94.HomeBloc(gh<_i494.SessionRepository>()),
    );
    gh.factory<_i563.LoginBloc>(
      () => _i563.LoginBloc(gh<_i494.SessionRepository>()),
    );
    gh.factory<_i160.RemindersBloc>(
      () => _i160.RemindersBloc(gh<_i494.ReminderRepository>()),
    );
    gh.factory<_i134.ReportsBloc>(
      () => _i134.ReportsBloc(
        gh<_i494.WalletRepository>(),
        gh<_i494.TransactionRepository>(),
      ),
    );
    gh.factory<_i398.SettingsBloc>(
      () => _i398.SettingsBloc(gh<_i494.SettingsRepository>()),
    );
    gh.factory<_i797.WorkspaceSettingsBloc>(
      () => _i797.WorkspaceSettingsBloc(
        gh<_i494.LedgerRepository>(),
        gh<_i494.CategoryRepository>(),
        gh<_i494.WalletRepository>(),
      ),
    );
    gh.factory<_i860.LoansBloc>(
      () => _i860.LoansBloc(
        gh<_i494.ContactRepository>(),
        gh<_i494.DebtRepository>(),
        gh<_i494.LedgerRepository>(),
        gh<_i494.WalletRepository>(),
        gh<_i494.CategoryRepository>(),
      ),
    );
    gh.factory<_i978.LedgerBloc>(
      () => _i978.LedgerBloc(
        gh<_i494.LedgerRepository>(),
        gh<_i494.CategoryRepository>(),
        gh<_i494.WalletRepository>(),
        gh<_i494.TransactionRepository>(),
        gh<_i494.ContactRepository>(),
        gh<_i494.DebtRepository>(),
      ),
    );
    gh.factory<_i1055.CsvImportBloc>(
      () => _i1055.CsvImportBloc(
        gh<_i494.LedgerRepository>(),
        gh<_i494.WalletRepository>(),
        gh<_i494.CategoryRepository>(),
        gh<_i494.ContactRepository>(),
        gh<_i494.TransactionRepository>(),
      ),
    );
    return this;
  }
}
