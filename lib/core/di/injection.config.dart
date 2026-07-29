// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:adithya_security_services/app/router/app_router.dart' as _i127;
import 'package:adithya_security_services/app/router/observers/app_route_observer.dart'
    as _i163;
import 'package:adithya_security_services/app/router/route_guards/auth_guard.dart'
    as _i663;
import 'package:adithya_security_services/app/router/route_guards/splash_guard.dart'
    as _i648;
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
    final networkModule = _$NetworkModule();
    gh.lazySingleton<_i979.HiveInterface>(() => storageModule.hive);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
        () => storageModule.secureStorage);
    gh.lazySingleton<_i860.RetryInterceptor>(() => _i860.RetryInterceptor());
    gh.lazySingleton<_i178.LoggerInterceptor>(() => _i178.LoggerInterceptor());
    gh.lazySingleton<_i106.ExceptionMapper>(() => _i106.ExceptionMapper());
    gh.lazySingleton<_i163.AppRouteObserver>(() => _i163.AppRouteObserver());
    gh.lazySingleton<_i648.SplashGuard>(() => _i648.DeferredSplashGuard());
    gh.lazySingleton<_i91.AuthTokenProvider>(
        () => _i91.EmptyAuthTokenProvider());
    gh.lazySingleton<_i454.NetworkInfo>(() => _i454.DeferredNetworkInfo());
    gh.lazySingleton<_i663.AuthGuard>(() => _i663.DeferredAuthGuard());
    gh.lazySingleton<_i929.LocalStorage>(
        () => _i128.HiveStorage(gh<_i979.HiveInterface>()));
    gh.lazySingleton<_i183.SecureStorage>(() =>
        _i36.FlutterSecureStorageService(gh<_i558.FlutterSecureStorage>()));
    gh.lazySingleton<_i91.AuthInterceptor>(
        () => _i91.AuthInterceptor(gh<_i91.AuthTokenProvider>()));
    gh.lazySingleton<_i689.DioFactory>(() => _i689.DioFactory(
          authInterceptor: gh<_i91.AuthInterceptor>(),
          loggerInterceptor: gh<_i178.LoggerInterceptor>(),
          retryInterceptor: gh<_i860.RetryInterceptor>(),
        ));
    gh.lazySingleton<_i127.AppRouter>(() => _i127.AppRouter(
          authGuard: gh<_i663.AuthGuard>(),
          splashGuard: gh<_i648.SplashGuard>(),
          routeObserver: gh<_i163.AppRouteObserver>(),
        ));
    gh.lazySingleton<_i361.Dio>(
        () => networkModule.dio(gh<_i689.DioFactory>()));
    gh.lazySingleton<_i284.DioClient>(() => _i284.DioClient(gh<_i361.Dio>()));
    return this;
  }
}

class _$StorageModule extends _i380.StorageModule {}

class _$NetworkModule extends _i663.NetworkModule {}
