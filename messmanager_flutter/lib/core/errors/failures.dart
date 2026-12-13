/// Base domain failure type mapped from Firebase and data-layer exceptions.
sealed class Failure {
  const Failure(this.messageKey, {this.detail, this.code});

  /// Localization key (e.g. `errors.network`) for UI translation.
  final String messageKey;
  final String? detail;
  final String? code;

  @override
  String toString() => detail ?? messageKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          messageKey == other.messageKey &&
          detail == other.detail &&
          code == other.code;

  @override
  int get hashCode => Object.hash(messageKey, detail, code);
}

final class ServerFailure extends Failure {
  const ServerFailure({super.detail, super.code}) : super('errors.server');
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.detail}) : super('errors.network');
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure({super.detail}) : super('errors.timeout');
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.detail, super.code}) : super('errors.unauthorized');
}

final class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure({super.detail, super.code}) : super('errors.permission_denied');
}

final class CycleClosedFailure extends Failure {
  const CycleClosedFailure({super.detail, super.code}) : super('errors.cycle_closed');
}

final class ConflictFailure extends Failure {
  const ConflictFailure({super.detail, super.code}) : super('errors.conflict');
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.detail, super.code}) : super('errors.not_found');
}

final class ValidationFailure extends Failure {
  const ValidationFailure({super.detail, super.code}) : super('errors.validation');
}

final class CacheFailure extends Failure {
  const CacheFailure({super.detail}) : super('errors.cache');
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({super.detail}) : super('errors.unknown');
}
