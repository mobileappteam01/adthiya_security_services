/// Base exception for the data / infrastructure layer.
///
/// Thrown inside data sources and repositories' private boundaries.
/// Must never cross into domain or presentation — map to [Failure] first.
abstract class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.cause,
  });

  /// Human-readable description suitable for logging / mapping.
  final String message;

  /// Optional machine-readable error code from the transport or cache layer.
  final String? code;

  /// Underlying cause when available (transport or platform error).
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType(message: $message, code: $code, cause: $cause)';
}
