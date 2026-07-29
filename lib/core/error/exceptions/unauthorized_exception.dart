import 'package:adithya_security_services/core/error/exceptions/app_exception.dart';

/// Raised when the backend rejects the caller as unauthenticated / forbidden.
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    required super.message,
    super.code,
    super.cause,
    this.statusCode,
  });

  /// Typically `401` or `403`.
  final int? statusCode;

  @override
  String toString() =>
      'UnauthorizedException(message: $message, code: $code, statusCode: $statusCode, cause: $cause)';
}
