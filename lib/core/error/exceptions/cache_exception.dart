import 'package:adithya_security_services/core/error/exceptions/app_exception.dart';

/// Raised when local cache / storage read or write fails.
class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.code,
    super.cause,
  });
}
