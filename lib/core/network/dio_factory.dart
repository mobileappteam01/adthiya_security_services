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
    required AuthInterceptor authInterceptor,
    required LoggerInterceptor loggerInterceptor,
    required RetryInterceptor retryInterceptor,
  })  : _authInterceptor = authInterceptor,
        _loggerInterceptor = loggerInterceptor,
        _retryInterceptor = retryInterceptor;

  final AuthInterceptor _authInterceptor;
  final LoggerInterceptor _loggerInterceptor;
  final RetryInterceptor _retryInterceptor;

  static const Duration _connectTimeout = Duration(seconds: 30);
  static const Duration _receiveTimeout = Duration(seconds: 30);
  static const Duration _sendTimeout = Duration(seconds: 30);

  /// Creates a fully configured [Dio] client.
  ///
  /// Base URL is left empty until flavor / environment config is introduced.
  Dio create() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
        sendTimeout: _sendTimeout,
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
