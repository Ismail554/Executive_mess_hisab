import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_exception.dart';
import 'failures.dart';

/// Translates Firebase and runtime errors into typed [AppException] and [Failure]s.
abstract final class ErrorMapper {
  static AppException fromObject(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseFunctionsException) return fromFunctionsException(error);
    if (error is FirebaseAuthException) return fromAuthException(error);
    if (error is FirebaseException) return fromFirebaseCode(error.code, error.message);
    if (error is FormatException) return ParseException(error.message, error);
    return UnknownException('An unexpected error occurred.', error);
  }

  static Failure toFailure(Object error) => fromObject(error).toFailure();

  /// Returns a localization key safe for UI display (never leaks raw stack text).
  static String localizationKey(Failure failure) => failure.messageKey;

  static AppException fromFunctionsException(FirebaseFunctionsException err) {
    return fromFirebaseCode(err.code, err.message);
  }

  static AppException fromAuthException(FirebaseAuthException err) {
    return switch (err.code) {
      'network-request-failed' => const NetworkException(),
      'too-many-requests' => const TimeoutException('Too many attempts. Try again later.'),
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' ||
      'user-disabled' ||
      'invalid-email' =>
        UnauthorizedException(err.message ?? 'Invalid credentials.', err.code),
      _ => UnauthorizedException(err.message ?? 'Authentication failed.', err.code),
    };
  }

  static AppException fromFirebaseCode(String code, [String? message]) {
    final cleanMessage = (message != null && message.trim().isNotEmpty) ? message.trim() : code;
    return switch (code) {
      'unavailable' => NetworkException(cleanMessage),
      'deadline-exceeded' => TimeoutException(cleanMessage),
      'unauthenticated' => UnauthorizedException(cleanMessage, code),
      'permission-denied' => PermissionDeniedException(cleanMessage, code),
      'failed-precondition' => CycleClosedException(cleanMessage, code),
      'already-exists' || 'aborted' => IdempotencyConflictException(cleanMessage, code),
      'not-found' => NotFoundException(cleanMessage, code),
      'invalid-argument' || 'out-of-range' => BadRequestException(cleanMessage, code),
      'internal' || 'data-loss' || 'unknown' => ServerException(cleanMessage, code),
      _ => UnknownException(cleanMessage),
    };
  }
}
