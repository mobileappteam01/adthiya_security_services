import 'package:adithya_security_services/core/error/failures/failure.dart';

/// Domain failure for local cache / storage problems.
class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
  });
}
