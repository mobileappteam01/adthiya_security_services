import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Extension point for transient-failure retries.
///
/// Passes errors through unchanged today. Override [shouldRetry],
/// [maxRetries], and [retryDelay] when a concrete policy is introduced.
@lazySingleton
class RetryInterceptor extends Interceptor {
  /// Maximum attempts after the initial request. `0` disables retries.
  int get maxRetries => 0;

  /// Whether [error] is eligible for a future retry policy.
  bool shouldRetry(DioException error) => false;

  /// Delay before the next attempt for [attempt] (zero-based).
  Duration retryDelay(int attempt) => Duration.zero;

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    // Retry orchestration will use [shouldRetry], [maxRetries], and
    // [retryDelay]. Until then, propagate the failure immediately.
    handler.next(err);
  }
}
