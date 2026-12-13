import '../../../../core/utils/result.dart';
import '../entities/mess_membership.dart';

/// Contract for Firebase authentication and active mess membership lookup.
abstract interface class AuthRepository {
  Future<Result<MessMembership>> getCurrentMembership({required String messId});
  Future<Result<MessMembership>> signIn({
    required String email,
    required String password,
    required String messId,
  });
  Future<Result<void>> signOut();
}
