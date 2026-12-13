import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/member_home_snapshot.dart';
import '../../domain/repositories/home_repository.dart';

part 'home_repository_impl.g.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({
    required this.firebaseReady,
    required this.connectivity,
  });

  final bool firebaseReady;
  final IConnectivityService connectivity;

  @override
  Future<Result<MemberHomeSnapshot>> fetchHomeSnapshot({required String messId}) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return const Result.empty();

      final isConnected = await connectivity.isConnected;
      final doc = await FirebaseFirestore.instance.doc(FirestorePaths.memberViewDoc(messId, user.uid)).get(
            GetOptions(source: isConnected ? Source.serverAndCache : Source.cache),
          );
      final data = doc.data();
      if (!doc.exists || data == null) return const Result.empty();

      return Result.success(
        MemberHomeSnapshot.fromJson(<String, dynamic>{'messId': messId, ...data}),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }
}

@Riverpod(keepAlive: true)
HomeRepository homeRepository(Ref ref) {
  return HomeRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
}
