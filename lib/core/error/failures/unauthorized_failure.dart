import 'package:adithya_security_services/core/error/failures/failure.dart';

/// Domain failure when the session is missing, expired, or forbidden.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    required super.message,
    super.code,
    this.statusCode,
  });

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}
