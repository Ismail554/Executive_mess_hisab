import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/mess_membership.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_repository_impl.g.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.firebaseReady, required this.localStorage});

  final bool firebaseReady;
  final ILocalStorageService localStorage;

  @override
  Future<Result<MessMembership>> getCurrentMembership({required String messId}) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return const Result.empty();

      final firestore = FirebaseFirestore.instance;
      final results = await Future.wait([
        firestore.doc(FirestorePaths.membershipDoc(messId, user.uid)).get(),
        firestore.doc(FirestorePaths.messDoc(messId)).get(),
      ]);
      final doc = results[0];
      final messDoc = results[1];
      final data = doc.data();
      if (!doc.exists || data == null) return const Result.empty();

      final activeCycle = messDoc.data()?['activeCycleId'] as String?;
      if (activeCycle != null && activeCycle.isNotEmpty) {
        await localStorage.setString(StorageKeys.activeCycleId, activeCycle);
      }

      return Result.success(
        MessMembership.fromJson(<String, dynamic>{
          'uid': user.uid,
          'messId': messId,
          'displayName': user.displayName ?? '',
          'email': user.email ?? '',
          ...data,
        }),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<MessMembership>> signIn({
    required String email,
    required String password,
    required String messId,
  }) async {
    if (!firebaseReady) {
      return Result.error(ErrorMapper.toFailure(const FormatException('Firebase not initialized')));
    }
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) return const Result.empty();
      return await getCurrentMembership(messId: messId);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    if (!firebaseReady) return const Result.success(null);
    try {
      await FirebaseAuth.instance.signOut();
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    localStorage: ref.watch(localStorageServiceProvider),
  );
}
