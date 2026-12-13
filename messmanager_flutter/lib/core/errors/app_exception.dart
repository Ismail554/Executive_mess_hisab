import 'failures.dart';

/// Base data-layer exception translated into domain [Failure]s by repositories.
sealed class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  Failure toFailure();

  @override
  String toString() => message;
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.', Object? cause]) : super(cause: cause);

  @override
  Failure toFailure() => NetworkFailure(detail: message);
}

final class TimeoutException extends AppException {
  const TimeoutException([super.message = 'Request timed out.', Object? cause]) : super(cause: cause);

  @override
  Failure toFailure() => TimeoutFailure(detail: message);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Authentication required.', String? code]) : super(code: code);

  @override
  Failure toFailure() => UnauthorizedFailure(detail: message, code: code);
}

final class PermissionDeniedException extends AppException {
  const PermissionDeniedException([super.message = 'Permission denied.', String? code]) : super(code: code);

  @override
  Failure toFailure() => PermissionDeniedFailure(detail: message, code: code);
}

final class CycleClosedException extends AppException {
  const CycleClosedException([super.message = 'Cycle or cutoff is locked.', String? code]) : super(code: code);

  @override
  Failure toFailure() => CycleClosedFailure(detail: message, code: code);
}

final class IdempotencyConflictException extends AppException {
  const IdempotencyConflictException([super.message = 'Operation conflict.', String? code]) : super(code: code);

  @override
  Failure toFailure() => ConflictFailure(detail: message, code: code);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Record not found.', String? code]) : super(code: code);

  @override
  Failure toFailure() => NotFoundFailure(detail: message, code: code);
}

final class BadRequestException extends AppException {
  const BadRequestException([super.message = 'Invalid input.', String? code]) : super(code: code);

  @override
  Failure toFailure() => ValidationFailure(detail: message, code: code);
}

final class ServerException extends AppException {
  const ServerException([super.message = 'Server error occurred.', String? code]) : super(code: code);

  @override
  Failure toFailure() => ServerFailure(detail: message, code: code);
}

final class ParseException extends AppException {
  const ParseException([super.message = 'Failed to parse payload.', Object? cause]) : super(cause: cause);

  @override
  Failure toFailure() => ServerFailure(detail: message);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Local storage error.', Object? cause]) : super(cause: cause);

  @override
  Failure toFailure() => CacheFailure(detail: message);
}

final class UnknownException extends AppException {
  const UnknownException([super.message = 'Unexpected error.', Object? cause]) : super(cause: cause);

  @override
  Failure toFailure() => UnexpectedFailure(detail: message);
}
