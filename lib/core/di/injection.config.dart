// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter_clean_arch_boilerplate/core/di/platform_module.dart'
    as _i1029;
import 'package:flutter_clean_arch_boilerplate/core/di/use_case_module.dart'
    as _i309;
import 'package:flutter_clean_arch_boilerplate/core/env/env.dart' as _i794;
import 'package:flutter_clean_arch_boilerplate/core/network/dio_client.dart'
    as _i1042;
import 'package:flutter_clean_arch_boilerplate/core/network/interceptors/http_inspector.dart'
    as _i432;
import 'package:flutter_clean_arch_boilerplate/core/storage/local_storage.dart'
    as _i306;
import 'package:flutter_clean_arch_boilerplate/core/storage/secure_storage.dart'
    as _i1002;
import 'package:flutter_clean_arch_boilerplate/core/utils/app_logger.dart'
    as _i1018;
import 'package:flutter_clean_arch_boilerplate/core/utils/device_info_service.dart'
    as _i1053;
import 'package:flutter_clean_arch_boilerplate/features/auth/data/datasources/auth_local_data_source.dart'
    as _i31;
import 'package:flutter_clean_arch_boilerplate/features/auth/data/datasources/auth_remote_data_source.dart'
    as _i766;
import 'package:flutter_clean_arch_boilerplate/features/auth/data/datasources/demo_auth_data_source.dart'
    as _i781;
import 'package:flutter_clean_arch_boilerplate/features/auth/data/repositories/auth_repository_impl.dart'
    as _i133;
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/repositories/auth_repository.dart'
    as _i882;
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/usecases/request_code.dart'
    as _i675;
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/usecases/restore_session.dart'
    as _i286;
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/usecases/sign_out.dart'
    as _i641;
import 'package:flutter_clean_arch_boilerplate/features/auth/domain/usecases/verify_code.dart'
    as _i963;
import 'package:flutter_clean_arch_boilerplate/features/auth/presentation/cubit/auth_cubit.dart'
    as _i597;
import 'package:flutter_clean_arch_boilerplate/features/tasks/data/datasources/task_local_data_source.dart'
    as _i73;
import 'package:flutter_clean_arch_boilerplate/features/tasks/data/repositories/task_repository_impl.dart'
    as _i936;
import 'package:flutter_clean_arch_boilerplate/features/tasks/domain/repositories/task_repository.dart'
    as _i606;
import 'package:flutter_clean_arch_boilerplate/features/tasks/domain/usecases/load_tasks.dart'
    as _i537;
import 'package:flutter_clean_arch_boilerplate/features/tasks/domain/usecases/save_tasks.dart'
    as _i804;
import 'package:flutter_clean_arch_boilerplate/features/tasks/presentation/cubit/tasks_cubit.dart'
    as _i744;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

const String _staging = 'staging';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final platformModule = _$PlatformModule();
    final useCaseModule = _$UseCaseModule();
    gh.lazySingleton<_i460.SharedPreferencesAsync>(
      () => platformModule.preferences,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => platformModule.secureStorage,
    );
    gh.lazySingleton<_i781.DemoAuthDataSource>(
      () => _i781.DemoAuthDataSource(),
    );
    gh.lazySingleton<_i432.HttpInspector>(
      () => _i432.HttpInspector(),
      registerFor: {_staging},
    );
    gh.lazySingleton<_i1002.SecureStorage>(
      () => _i1002.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i306.LocalStorage>(
      () => _i306.LocalStorage(gh<_i460.SharedPreferencesAsync>()),
    );
    gh.lazySingleton<_i73.TaskLocalDataSource>(
      () => _i73.TaskLocalDataSource(gh<_i306.LocalStorage>()),
    );
    gh.lazySingleton<_i1018.AppLogger>(
      () => _i1018.AppLogger(gh<_i794.AppConfig>()),
    );
    gh.lazySingleton<_i606.TaskRepository>(
      () => _i936.TaskRepositoryImpl(gh<_i73.TaskLocalDataSource>()),
    );
    gh.lazySingleton<_i31.AuthLocalDataSource>(
      () => _i31.AuthLocalDataSource(gh<_i1002.SecureStorage>()),
    );
    gh.factory<_i537.LoadTasks>(
      () => useCaseModule.loadTasks(gh<_i606.TaskRepository>()),
    );
    gh.factory<_i804.SaveTasks>(
      () => useCaseModule.saveTasks(gh<_i606.TaskRepository>()),
    );
    gh.lazySingleton<_i1042.DioClient>(
      () => _i1042.DioClient(
        gh<_i794.AppConfig>(),
        gh<_i1002.SecureStorage>(),
        gh<_i1018.AppLogger>(),
        gh<_i1053.DeviceDetails>(),
      ),
      dispose: (i) => i.close(),
    );
    gh.lazySingleton<_i766.AuthRemoteDataSource>(
      () => _i766.AuthRemoteDataSource(
        gh<_i1042.DioClient>(),
        gh<_i781.DemoAuthDataSource>(),
        gh<_i794.AppConfig>(),
      ),
    );
    gh.factory<_i744.TasksCubit>(
      () => _i744.TasksCubit(gh<_i537.LoadTasks>(), gh<_i804.SaveTasks>()),
    );
    gh.lazySingleton<_i882.AuthRepository>(
      () => _i133.AuthRepositoryImpl(
        gh<_i766.AuthRemoteDataSource>(),
        gh<_i31.AuthLocalDataSource>(),
        gh<_i794.AppConfig>(),
      ),
    );
    gh.factory<_i675.RequestCode>(
      () => useCaseModule.requestCode(gh<_i882.AuthRepository>()),
    );
    gh.factory<_i963.VerifyCode>(
      () => useCaseModule.verifyCode(gh<_i882.AuthRepository>()),
    );
    gh.factory<_i286.RestoreSession>(
      () => useCaseModule.restoreSession(gh<_i882.AuthRepository>()),
    );
    gh.factory<_i641.SignOut>(
      () => useCaseModule.signOut(gh<_i882.AuthRepository>()),
    );
    gh.factory<_i597.AuthCubit>(
      () => _i597.AuthCubit(
        gh<_i286.RestoreSession>(),
        gh<_i675.RequestCode>(),
        gh<_i963.VerifyCode>(),
        gh<_i641.SignOut>(),
      ),
    );
    return this;
  }
}

class _$PlatformModule extends _i1029.PlatformModule {}

class _$UseCaseModule extends _i309.UseCaseModule {}
