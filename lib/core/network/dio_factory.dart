import 'package:adithya_security_services/app/config/app_config.dart';
import 'package:adithya_security_services/core/network/interceptors/auth_interceptor.dart';
import 'package:adithya_security_services/core/network/interceptors/logger_interceptor.dart';
import 'package:adithya_security_services/core/network/interceptors/retry_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Builds a configured [Dio] instance for the application.
///
/// Owns BaseOptions and interceptor wiring so the rest of the app never
/// constructs HTTP clients ad hoc (Single Responsibility).
@lazySingleton
class DioFactory {
  DioFactory({
    required AppConfig appConfig,
    required AuthInterceptor authInterceptor,
    required LoggerInterceptor loggerInterceptor,
    required RetryInterceptor retryInterceptor,
  })  : _appConfig = appConfig,
        _authInterceptor = authInterceptor,
        _loggerInterceptor = loggerInterceptor,
        _retryInterceptor = retryInterceptor;

  final AppConfig _appConfig;
  final AuthInterceptor _authInterceptor;
  final LoggerInterceptor _loggerInterceptor;
  final RetryInterceptor _retryInterceptor;

  /// Creates a fully configured [Dio] client from [AppConfig].
  Dio create() {
    final timeout = _appConfig.apiTimeout;

    final dio = Dio(
      BaseOptions(
        baseUrl: _appConfig.baseUrl,
        connectTimeout: timeout,
        receiveTimeout: timeout,
        sendTimeout: timeout,
        headers: const <String, dynamic>{
          Headers.acceptHeader: Headers.jsonContentType,
          Headers.contentTypeHeader: Headers.jsonContentType,
        },
      ),
    );

    // Request order: auth → logger → retry.
    // Response/error order is the reverse (Dio interceptor stack).
    dio.interceptors.addAll(<Interceptor>[
      _authInterceptor,
      _loggerInterceptor,
      _retryInterceptor,
    ]);

    return dio;
  }
}
