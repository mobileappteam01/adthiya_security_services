import 'package:adithya_security_services/core/error/failures/failure.dart';

/// Domain failure for remote / connectivity problems.
class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
    this.statusCode,
  });

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}
