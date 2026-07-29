import 'package:adithya_security_services/core/error/failures/failure.dart';

/// Domain failure for unclassified errors.
class UnknownFailure extends Failure {
  const UnknownFailure({
    required super.message,
    super.code,
  });
}
