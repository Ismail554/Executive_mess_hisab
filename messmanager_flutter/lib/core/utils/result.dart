import '../errors/failures.dart';

/// Exhaustive sealed outcome returned by repositories across the app.
sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = Success<T>;
  const factory Result.empty([String? message]) = Empty<T>;
  const factory Result.error(Failure failure) = Error<T>;

  bool get isSuccess => this is Success<T>;
  bool get isEmpty => this is Empty<T>;
  bool get isError => this is Error<T>;

  T? get dataOrNull => switch (this) {
        Success<T>(:final data) => data,
        _ => null,
      };

  Failure? get failureOrNull => switch (this) {
        Error<T>(:final failure) => failure,
        _ => null,
      };

  R when<R>({
    required R Function(T data) success,
    required R Function(String? message) empty,
    required R Function(Failure failure) error,
  }) {
    return switch (this) {
      Success<T>(:final data) => success(data),
      Empty<T>(:final message) => empty(message),
      Error<T>(:final failure) => error(failure),
    };
  }

  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(:final data) => Result.success(transform(data)),
      Empty<T>(:final message) => Result.empty(message),
      Error<T>(:final failure) => Result.error(failure),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Empty<T> extends Result<T> {
  const Empty([this.message]);
  final String? message;
}

final class Error<T> extends Result<T> {
  const Error(this.failure);
  final Failure failure;
}
