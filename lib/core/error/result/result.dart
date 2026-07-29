import 'package:adithya_security_services/core/error/failures/failure.dart';

/// Either-style outcome of an operation that can fail without throwing.
///
/// Repositories return [Result] so callers handle [Success] and
/// [FailureResult] exhaustively instead of catching exceptions.
sealed class Result<T> {
  const Result();

  /// Whether this instance is a [Success].
  bool get isSuccess => this is Success<T>;

  /// Whether this instance is a [FailureResult].
  bool get isFailure => this is FailureResult<T>;

  /// Payload when successful; otherwise `null`.
  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        FailureResult<T>() => null,
      };

  /// Failure when unsuccessful; otherwise `null`.
  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        FailureResult<T>(:final failure) => failure,
      };

  /// Either-style fold over success and failure branches.
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(:final data) => onSuccess(data),
      FailureResult<T>(:final failure) => onFailure(failure),
    };
  }

  /// Maps the success value while preserving failure.
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(:final data) => Success<R>(transform(data)),
      FailureResult<T>(:final failure) => FailureResult<R>(failure),
    };
  }

  /// Maps the failure while preserving success.
  Result<T> mapFailure(Failure Function(Failure failure) transform) {
    return switch (this) {
      Success<T>() => this,
      FailureResult<T>(:final failure) => FailureResult<T>(transform(failure)),
    };
  }
}

/// Successful [Result] carrying [data].
final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

/// Failed [Result] carrying a domain [Failure].
final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final Failure failure;
}
