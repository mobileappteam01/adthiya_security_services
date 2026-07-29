import 'package:adithya_security_services/core/error/exceptions/app_exception.dart';

/// Raised when a remote HTTP / connectivity operation fails.
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.cause,
    this.statusCode,
  });

  /// HTTP status when the failure originated from a response.
  final int? statusCode;

  @override
  String toString() =>
      'NetworkException(message: $message, code: $code, statusCode: $statusCode, cause: $cause)';
}
