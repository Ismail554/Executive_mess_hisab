import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messmanager/core/errors/error_mapper.dart';
import 'package:messmanager/core/errors/failures.dart';

void main() {
  group('ErrorMapper', () {
    test('maps FirebaseFunctionsException codes to typed V4 failures', () {
      expect(
        ErrorMapper.toFailure(FirebaseFunctionsException(code: 'permission-denied', message: 'Denied')),
        isA<PermissionDeniedFailure>(),
      );
      expect(
        ErrorMapper.toFailure(FirebaseFunctionsException(code: 'failed-precondition', message: 'Closed')),
        isA<CycleClosedFailure>(),
      );
      expect(
        ErrorMapper.toFailure(FirebaseFunctionsException(code: 'already-exists', message: 'Duplicate')),
        isA<ConflictFailure>(),
      );
      expect(
        ErrorMapper.toFailure(FirebaseFunctionsException(code: 'unavailable', message: 'Offline')),
        isA<NetworkFailure>(),
      );
    });

    test('maps FirebaseAuthException codes to NetworkFailure or UnauthorizedFailure', () {
      expect(
        ErrorMapper.toFailure(FirebaseAuthException(code: 'network-request-failed')),
        isA<NetworkFailure>(),
      );
      expect(
        ErrorMapper.toFailure(FirebaseAuthException(code: 'invalid-credential')),
        isA<UnauthorizedFailure>(),
      );
    });

    test('never leaks raw FormatException details as localization key', () {
      final failure = ErrorMapper.toFailure(const FormatException('bad json'));
      expect(failure, isA<ServerFailure>());
      expect(ErrorMapper.localizationKey(failure), 'errors.server');
    });
  });
}
