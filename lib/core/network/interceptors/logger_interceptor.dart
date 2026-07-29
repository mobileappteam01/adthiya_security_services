import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

/// Logs request/response details for local debugging.
///
/// Completely no-ops in release builds ([kReleaseMode]) so production traffic
/// is never written to device logs.
@lazySingleton
class LoggerInterceptor extends Interceptor {
  LoggerInterceptor()
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            errorMethodCount: 5,
            lineLength: 100,
          ),
        );

  final Logger _logger;

  static const String _startTimeExtraKey = 'logger_request_start';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (kReleaseMode) {
      handler.next(options);
      return;
    }

    options.extra[_startTimeExtraKey] = DateTime.now();

    _logger.d(
      [
        '→ REQUEST',
        'URL: ${options.uri}',
        'METHOD: ${options.method}',
        'HEADERS: ${_redactHeaders(options.headers)}',
        'BODY: ${options.data}',
      ].join('\n'),
    );

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kReleaseMode) {
      handler.next(response);
      return;
    }

    final duration = _elapsed(response.requestOptions);

    _logger.d(
      [
        '← RESPONSE',
        'URL: ${response.requestOptions.uri}',
        'STATUS: ${response.statusCode}',
        'DURATION: ${duration.inMilliseconds}ms',
        'HEADERS: ${response.headers.map}',
        'BODY: ${response.data}',
      ].join('\n'),
    );

    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    if (kReleaseMode) {
      handler.next(err);
      return;
    }

    final duration = _elapsed(err.requestOptions);

    _logger.e(
      [
        '✖ ERROR',
        'URL: ${err.requestOptions.uri}',
        'TYPE: ${err.type}',
        'STATUS: ${err.response?.statusCode}',
        'DURATION: ${duration.inMilliseconds}ms',
        'MESSAGE: ${err.message}',
        'BODY: ${err.response?.data}',
      ].join('\n'),
      error: err,
      stackTrace: err.stackTrace,
    );

    handler.next(err);
  }

  Duration _elapsed(RequestOptions options) {
    final start = options.extra[_startTimeExtraKey];
    if (start is DateTime) {
      return DateTime.now().difference(start);
    }
    return Duration.zero;
  }

  Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    final redacted = Map<String, dynamic>.from(headers);
    const authorizationKey = 'Authorization';
    if (redacted.containsKey(authorizationKey)) {
      redacted[authorizationKey] = '***';
    }
    return redacted;
  }
}
