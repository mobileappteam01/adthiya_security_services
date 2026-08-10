// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:adithya_security_services/app/config/app_config.dart' as _i53;
import 'package:adithya_security_services/app/router/app_router.dart' as _i127;
import 'package:adithya_security_services/app/router/observers/app_route_observer.dart'
    as _i163;
import 'package:adithya_security_services/app/router/route_guards/auth_guard.dart'
    as _i663;
import 'package:adithya_security_services/app/router/route_guards/splash_guard.dart'
    as _i648;
import 'package:adithya_security_services/app/theme/app_theme_cubit.dart'
    as _i589;
import 'package:adithya_security_services/core/di/modules/config_module.dart'
    as _i675;
import 'package:adithya_security_services/core/di/modules/network_module.dart'
    as _i663;
import 'package:adithya_security_services/core/di/modules/storage_module.dart'
    as _i380;
import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart'
    as _i106;
import 'package:adithya_security_services/core/network/dio_client.dart'
    as _i284;
import 'package:adithya_security_services/core/network/dio_factory.dart'
    as _i689;
import 'package:adithya_security_services/core/network/interceptors/auth_interceptor.dart'
    as _i91;
import 'package:adithya_security_services/core/network/interceptors/logger_interceptor.dart'
    as _i178;
import 'package:adithya_security_services/core/network/interceptors/retry_interceptor.dart'
    as _i860;
import 'package:adithya_security_services/core/network/network_info.dart'
    as _i454;
import 'package:adithya_security_services/core/storage/local/hive_storage.dart'
    as _i128;
import 'package:adithya_security_services/core/storage/local/local_storage.dart'
    as _i929;
import 'package:adithya_security_services/core/storage/secure/flutter_secure_storage_service.dart'
    as _i36;
import 'package:adithya_security_services/core/storage/secure/secure_storage.dart'
    as _i183;
import 'package:adithya_security_services/features/app_update/data/datasources/app_update_remote_datasource.dart'
    as _i812;
import 'package:adithya_security_services/features/app_update/data/datasources/app_update_remote_datasource_impl.dart'
    as _i244;
import 'package:adithya_security_services/features/app_update/data/repositories/app_update_repository_impl.dart'
    as _i492;
import 'package:adithya_security_services/features/app_update/data/services/device_app_platform_provider.dart'
    as _i999;
import 'package:adithya_security_services/features/app_update/data/services/package_info_app_version_provider.dart'
    as _i857;
import 'package:adithya_security_services/features/app_update/domain/repositories/app_update_repository.dart'
    as _i529;
import 'package:adithya_security_services/features/app_update/domain/services/app_platform_provider.dart'
    as _i518;
import 'package:adithya_security_services/features/app_update/domain/services/app_version_provider.dart'
    as _i143;
import 'package:adithya_security_services/features/app_update/domain/usecases/evaluate_app_update_use_case.dart'
    as _i84;
import 'package:adithya_security_services/features/app_update/domain/usecases/get_app_update_use_case.dart'
    as _i439;
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_bloc.dart'
    as _i998;
import 'package:adithya_security_services/features/authentication/data/datasources/authentication_remote_datasource.dart'
    as _i142;
import 'package:adithya_security_services/features/authentication/data/datasources/authentication_remote_datasource_impl.dart'
    as _i268;
import 'package:adithya_security_services/features/authentication/data/datasources/secure_storage_auth_token_provider.dart'
    as _i385;
import 'package:adithya_security_services/features/authentication/data/repositories/authentication_repository_impl.dart'
    as _i1060;
import 'package:adithya_security_services/features/authentication/domain/repositories/authentication_repository.dart'
    as _i41;
import 'package:adithya_security_services/features/authentication/domain/usecases/check_auth_session_use_case.dart'
    as _i1031;
import 'package:adithya_security_services/features/authentication/domain/usecases/get_current_user_use_case.dart'
    as _i396;
import 'package:adithya_security_services/features/authentication/domain/usecases/login_use_case.dart'
    as _i307;
import 'package:adithya_security_services/features/authentication/domain/usecases/logout_use_case.dart'
    as _i84;
import 'package:adithya_security_services/features/authentication/presentation/bloc/authentication_bloc.dart'
    as _i964;
import 'package:adithya_security_services/features/dashboard/data/datasources/dashboard_remote_datasource.dart'
    as _i145;
import 'package:adithya_security_services/features/dashboard/data/datasources/dashboard_remote_datasource_impl.dart'
    as _i523;
import 'package:adithya_security_services/features/dashboard/data/repositories/dashboard_repository_impl.dart'
    as _i99;
import 'package:adithya_security_services/features/dashboard/domain/repositories/dashboard_repository.dart'
    as _i224;
import 'package:adithya_security_services/features/dashboard/domain/usecases/get_dashboard_use_case.dart'
    as _i445;
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_bloc.dart'
    as _i918;
import 'package:adithya_security_services/features/employees/data/datasources/employee_remote_datasource.dart'
    as _i682;
import 'package:adithya_security_services/features/employees/data/datasources/employee_remote_datasource_impl.dart'
    as _i654;
import 'package:adithya_security_services/features/employees/data/repositories/employee_repository_impl.dart'
    as _i799;
import 'package:adithya_security_services/features/employees/domain/repositories/employee_repository.dart'
    as _i794;
import 'package:adithya_security_services/features/employees/domain/usecases/get_employees_use_case.dart'
    as _i914;
import 'package:adithya_security_services/features/employees/presentation/bloc/employee_bloc.dart'
    as _i344;
import 'package:adithya_security_services/features/guards/data/datasources/guards_remote_datasource.dart'
    as _i222;
import 'package:adithya_security_services/features/guards/data/datasources/guards_remote_datasource_impl.dart'
    as _i972;
import 'package:adithya_security_services/features/guards/data/repositories/guards_repository_impl.dart'
    as _i798;
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart'
    as _i911;
import 'package:adithya_security_services/features/guards/domain/usecases/get_guard_employee_detail_use_case.dart'
    as _i186;
import 'package:adithya_security_services/features/guards/domain/usecases/get_guards_use_case.dart'
    as _i315;
import 'package:adithya_security_services/features/guards/domain/usecases/save_guard_overtime_use_case.dart'
    as _i453;
import 'package:adithya_security_services/features/guards/domain/usecases/set_guard_attendance_use_case.dart'
    as _i800;
import 'package:adithya_security_services/features/guards/presentation/bloc/guard_profile_bloc.dart'
    as _i963;
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_bloc.dart'
    as _i47;
import 'package:adithya_security_services/features/profile/presentation/bloc/profile_bloc.dart'
    as _i72;
import 'package:adithya_security_services/features/support_tickets/data/datasources/support_tickets_remote_datasource.dart'
    as _i928;
import 'package:adithya_security_services/features/support_tickets/data/datasources/support_tickets_remote_datasource_impl.dart'
    as _i298;
import 'package:adithya_security_services/features/support_tickets/data/repositories/support_tickets_repository_impl.dart'
    as _i250;
import 'package:adithya_security_services/features/support_tickets/domain/repositories/support_tickets_repository.dart'
    as _i180;
import 'package:adithya_security_services/features/support_tickets/domain/usecases/create_support_ticket_use_case.dart'
    as _i604;
import 'package:adithya_security_services/features/support_tickets/domain/usecases/get_support_ticket_detail_use_case.dart'
    as _i372;
import 'package:adithya_security_services/features/support_tickets/domain/usecases/get_support_tickets_use_case.dart'
    as _i741;
import 'package:adithya_security_services/features/support_tickets/domain/usecases/reply_support_ticket_use_case.dart'
    as _i376;
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_bloc.dart'
    as _i466;
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_ticket_detail_bloc.dart'
    as _i905;
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_tickets_list_bloc.dart'
    as _i681;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:hive/hive.dart' as _i979;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final storageModule = _$StorageModule();
    final configModule = _$ConfigModule();
    final networkModule = _$NetworkModule();
    gh.lazySingleton<_i979.HiveInterface>(() => storageModule.hive);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
        () => storageModule.secureStorage);
    gh.lazySingleton<_i53.AppConfig>(() => configModule.config());
    gh.lazySingleton<_i860.RetryInterceptor>(() => _i860.RetryInterceptor());
    gh.lazySingleton<_i106.ExceptionMapper>(() => _i106.ExceptionMapper());
    gh.lazySingleton<_i163.AppRouteObserver>(() => _i163.AppRouteObserver());
    gh.lazySingleton<_i518.AppPlatformProvider>(
        () => _i999.DeviceAppPlatformProvider());
    gh.lazySingleton<_i648.SplashGuard>(() => _i648.DeferredSplashGuard());
    gh.lazySingleton<_i454.NetworkInfo>(() => _i454.DeferredNetworkInfo());
    gh.lazySingleton<_i143.AppVersionProvider>(
        () => _i857.PackageInfoAppVersionProvider());
    gh.lazySingleton<_i929.LocalStorage>(
        () => _i128.HiveStorage(gh<_i979.HiveInterface>()));
    gh.lazySingleton<_i183.SecureStorage>(() =>
        _i36.FlutterSecureStorageService(gh<_i558.FlutterSecureStorage>()));
    gh.lazySingleton<_i178.LoggerInterceptor>(
        () => _i178.LoggerInterceptor(gh<_i53.AppConfig>()));
    gh.lazySingleton<_i91.AuthTokenProvider>(
        () => _i385.SecureStorageAuthTokenProvider(gh<_i183.SecureStorage>()));
    gh.lazySingleton<_i589.AppThemeCubit>(
        () => _i589.AppThemeCubit(gh<_i929.LocalStorage>()));
    gh.lazySingleton<_i663.AuthGuard>(
        () => _i663.DeferredAuthGuard(gh<_i183.SecureStorage>()));
    gh.lazySingleton<_i91.AuthInterceptor>(
        () => _i91.AuthInterceptor(gh<_i91.AuthTokenProvider>()));
    gh.lazySingleton<_i127.AppRouter>(() => _i127.AppRouter(
          authGuard: gh<_i663.AuthGuard>(),
          splashGuard: gh<_i648.SplashGuard>(),
          routeObserver: gh<_i163.AppRouteObserver>(),
        ));
    gh.lazySingleton<_i689.DioFactory>(() => _i689.DioFactory(
          appConfig: gh<_i53.AppConfig>(),
          authInterceptor: gh<_i91.AuthInterceptor>(),
          loggerInterceptor: gh<_i178.LoggerInterceptor>(),
          retryInterceptor: gh<_i860.RetryInterceptor>(),
        ));
    gh.lazySingleton<_i361.Dio>(
        () => networkModule.dio(gh<_i689.DioFactory>()));
    gh.lazySingleton<_i284.DioClient>(() => _i284.DioClient(gh<_i361.Dio>()));
    gh.lazySingleton<_i222.GuardsRemoteDataSource>(
        () => _i972.GuardsRemoteDataSourceImpl(
              gh<_i284.DioClient>(),
              gh<_i53.AppConfig>(),
            ));
    gh.lazySingleton<_i145.DashboardRemoteDataSource>(
        () => _i523.DashboardRemoteDataSourceImpl(
              gh<_i284.DioClient>(),
              gh<_i53.AppConfig>(),
            ));
    gh.lazySingleton<_i224.DashboardRepository>(
        () => _i99.DashboardRepositoryImpl(
              gh<_i145.DashboardRemoteDataSource>(),
              gh<_i106.ExceptionMapper>(),
            ));
    gh.lazySingleton<_i928.SupportTicketsRemoteDataSource>(
        () => _i298.SupportTicketsRemoteDataSourceImpl(gh<_i284.DioClient>()));
    gh.lazySingleton<_i142.AuthenticationRemoteDataSource>(
        () => _i268.AuthenticationRemoteDataSourceImpl(gh<_i284.DioClient>()));
    gh.factory<_i445.GetDashboardUseCase>(
        () => _i445.GetDashboardUseCase(gh<_i224.DashboardRepository>()));
    gh.lazySingleton<_i911.GuardsRepository>(() => _i798.GuardsRepositoryImpl(
          gh<_i222.GuardsRemoteDataSource>(),
          gh<_i106.ExceptionMapper>(),
        ));
    gh.lazySingleton<_i812.AppUpdateRemoteDataSource>(
        () => _i244.AppUpdateRemoteDataSourceImpl(
              gh<_i284.DioClient>(),
              gh<_i53.AppConfig>(),
            ));
    gh.lazySingleton<_i529.AppUpdateRepository>(
        () => _i492.AppUpdateRepositoryImpl(
              gh<_i812.AppUpdateRemoteDataSource>(),
              gh<_i106.ExceptionMapper>(),
            ));
    gh.lazySingleton<_i682.EmployeeRemoteDataSource>(
        () => _i654.EmployeeRemoteDataSourceImpl(
              gh<_i284.DioClient>(),
              gh<_i53.AppConfig>(),
            ));
    gh.lazySingleton<_i180.SupportTicketsRepository>(
        () => _i250.SupportTicketsRepositoryImpl(
              gh<_i928.SupportTicketsRemoteDataSource>(),
              gh<_i106.ExceptionMapper>(),
            ));
    gh.lazySingleton<_i41.AuthenticationRepository>(
        () => _i1060.AuthenticationRepositoryImpl(
              gh<_i142.AuthenticationRemoteDataSource>(),
              gh<_i183.SecureStorage>(),
              gh<_i929.LocalStorage>(),
              gh<_i106.ExceptionMapper>(),
            ));
    gh.factory<_i439.GetAppUpdateUseCase>(
        () => _i439.GetAppUpdateUseCase(gh<_i529.AppUpdateRepository>()));
    gh.factory<_i1031.CheckAuthSessionUseCase>(() =>
        _i1031.CheckAuthSessionUseCase(gh<_i41.AuthenticationRepository>()));
    gh.factory<_i84.LogoutUseCase>(
        () => _i84.LogoutUseCase(gh<_i41.AuthenticationRepository>()));
    gh.factory<_i396.GetCurrentUserUseCase>(
        () => _i396.GetCurrentUserUseCase(gh<_i41.AuthenticationRepository>()));
    gh.factory<_i307.LoginUseCase>(
        () => _i307.LoginUseCase(gh<_i41.AuthenticationRepository>()));
    gh.lazySingleton<_i794.EmployeeRepository>(
        () => _i799.EmployeeRepositoryImpl(
              gh<_i682.EmployeeRemoteDataSource>(),
              gh<_i106.ExceptionMapper>(),
            ));
    gh.factory<_i918.DashboardBloc>(
        () => _i918.DashboardBloc(gh<_i445.GetDashboardUseCase>()));
    gh.factory<_i72.ProfileBloc>(
        () => _i72.ProfileBloc(gh<_i396.GetCurrentUserUseCase>()));
    gh.factory<_i964.AuthenticationBloc>(
        () => _i964.AuthenticationBloc(gh<_i307.LoginUseCase>()));
    gh.factory<_i453.SaveGuardOvertimeUseCase>(
        () => _i453.SaveGuardOvertimeUseCase(gh<_i911.GuardsRepository>()));
    gh.factory<_i315.GetGuardsUseCase>(
        () => _i315.GetGuardsUseCase(gh<_i911.GuardsRepository>()));
    gh.factory<_i800.SetGuardAttendanceUseCase>(
        () => _i800.SetGuardAttendanceUseCase(gh<_i911.GuardsRepository>()));
    gh.factory<_i186.GetGuardEmployeeDetailUseCase>(() =>
        _i186.GetGuardEmployeeDetailUseCase(gh<_i911.GuardsRepository>()));
    gh.factory<_i963.GuardProfileBloc>(() =>
        _i963.GuardProfileBloc(gh<_i186.GetGuardEmployeeDetailUseCase>()));
    gh.factory<_i372.GetSupportTicketDetailUseCase>(() =>
        _i372.GetSupportTicketDetailUseCase(
            gh<_i180.SupportTicketsRepository>()));
    gh.factory<_i376.ReplySupportTicketUseCase>(() =>
        _i376.ReplySupportTicketUseCase(gh<_i180.SupportTicketsRepository>()));
    gh.factory<_i741.GetSupportTicketsUseCase>(() =>
        _i741.GetSupportTicketsUseCase(gh<_i180.SupportTicketsRepository>()));
    gh.factory<_i604.CreateSupportTicketUseCase>(() =>
        _i604.CreateSupportTicketUseCase(gh<_i180.SupportTicketsRepository>()));
    gh.factory<_i47.GuardsBloc>(() => _i47.GuardsBloc(
          gh<_i315.GetGuardsUseCase>(),
          gh<_i800.SetGuardAttendanceUseCase>(),
          gh<_i453.SaveGuardOvertimeUseCase>(),
        ));
    gh.factory<_i466.CreateSupportTicketBloc>(() =>
        _i466.CreateSupportTicketBloc(gh<_i604.CreateSupportTicketUseCase>()));
    gh.factory<_i84.EvaluateAppUpdateUseCase>(
        () => _i84.EvaluateAppUpdateUseCase(
              gh<_i529.AppUpdateRepository>(),
              gh<_i143.AppVersionProvider>(),
              gh<_i518.AppPlatformProvider>(),
            ));
    gh.factory<_i914.GetEmployeesUseCase>(
        () => _i914.GetEmployeesUseCase(gh<_i794.EmployeeRepository>()));
    gh.factory<_i344.EmployeeBloc>(
        () => _i344.EmployeeBloc(gh<_i914.GetEmployeesUseCase>()));
    gh.factory<_i998.AppUpdateBloc>(
        () => _i998.AppUpdateBloc(gh<_i84.EvaluateAppUpdateUseCase>()));
    gh.factory<_i905.SupportTicketDetailBloc>(
        () => _i905.SupportTicketDetailBloc(
              gh<_i372.GetSupportTicketDetailUseCase>(),
              gh<_i376.ReplySupportTicketUseCase>(),
            ));
    gh.factory<_i681.SupportTicketsListBloc>(() =>
        _i681.SupportTicketsListBloc(gh<_i741.GetSupportTicketsUseCase>()));
    return this;
  }
}

class _$StorageModule extends _i380.StorageModule {}

class _$ConfigModule extends _i675.ConfigModule {}

class _$NetworkModule extends _i663.NetworkModule {}
