import 'package:adithya_security_services/core/error/exceptions/app_exception.dart';

/// Fallback for unexpected errors that do not match a known category.
class UnknownException extends AppException {
  const UnknownException({
    required super.message,
    super.code,
    super.cause,
  });
}
