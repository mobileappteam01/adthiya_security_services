import 'package:adithya_security_services/core/error/exceptions/app_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/cache_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unauthorized_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unknown_exception.dart';
import 'package:adithya_security_services/core/error/failures/cache_failure.dart';
import 'package:adithya_security_services/core/error/failures/failure.dart';
import 'package:adithya_security_services/core/error/failures/network_failure.dart';
import 'package:adithya_security_services/core/error/failures/unauthorized_failure.dart';
import 'package:adithya_security_services/core/error/failures/unknown_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Converts infrastructure exceptions into domain [Failure] values.
///
/// Keeps Dio / platform types behind the repository boundary so upper layers
/// only observe [Failure] via [Result].
@lazySingleton
class ExceptionMapper {
  /// Maps any thrown [error] to a [Failure].
  Failure map(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) {
      return error;
    }
    if (error is AppException) {
      return _mapAppException(error);
    }
    if (error is DioException) {
      return _mapDioException(error);
    }
    return UnknownFailure(
      message: error.toString(),
      code: 'unknown',
    );
  }

  /// Convenience: run [action] and wrap the outcome as [Result].
  Future<Result<T>> runGuarded<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } on Object catch (error, stackTrace) {
      return FailureResult<T>(map(error, stackTrace));
    }
  }

  Failure _mapAppException(AppException exception) {
    return switch (exception) {
      UnauthorizedException(
        :final message,
        :final code,
        :final statusCode,
      ) =>
        UnauthorizedFailure(
          message: message,
          code: code,
          statusCode: statusCode,
        ),
      NetworkException(
        :final message,
        :final code,
        :final statusCode,
      ) =>
        NetworkFailure(
          message: message,
          code: code,
          statusCode: statusCode,
        ),
      CacheException(:final message, :final code) => CacheFailure(
          message: message,
          code: code,
        ),
      UnknownException(:final message, :final code) => UnknownFailure(
          message: message,
          code: code,
        ),
      AppException(:final message, :final code) => UnknownFailure(
          message: message,
          code: code,
        ),
    };
  }

  Failure _mapDioException(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final responseMessage = _dioResponseMessage(exception);

    if (statusCode == 401 || statusCode == 403) {
      return UnauthorizedFailure(
        message: responseMessage ?? 'Unauthorized request',
        code: 'http_$statusCode',
        statusCode: statusCode,
      );
    }

    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        NetworkFailure(
          message: responseMessage ?? 'Connection timed out',
          code: exception.type.name,
          statusCode: statusCode,
        ),
      DioExceptionType.connectionError => NetworkFailure(
          message: responseMessage ?? 'No internet connection',
          code: exception.type.name,
          statusCode: statusCode,
        ),
      DioExceptionType.badCertificate => NetworkFailure(
          message: responseMessage ?? 'Invalid SSL certificate',
          code: exception.type.name,
          statusCode: statusCode,
        ),
      DioExceptionType.cancel => NetworkFailure(
          message: responseMessage ?? 'Request cancelled',
          code: exception.type.name,
          statusCode: statusCode,
        ),
      DioExceptionType.badResponse => NetworkFailure(
          message: responseMessage ?? 'Unexpected server response',
          code: statusCode != null ? 'http_$statusCode' : exception.type.name,
          statusCode: statusCode,
        ),
      DioExceptionType.unknown => NetworkFailure(
          message: responseMessage ?? 'Unexpected network error',
          code: exception.type.name,
          statusCode: statusCode,
        ),
    };
  }

  String? _dioResponseMessage(DioException exception) {
    final data = exception.response?.data;
    if (data is Map) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message != null) {
        return message.toString();
      }
    }
    if (data is String && data.trim().isNotEmpty) {
      return data;
    }
    return exception.message;
  }
}
