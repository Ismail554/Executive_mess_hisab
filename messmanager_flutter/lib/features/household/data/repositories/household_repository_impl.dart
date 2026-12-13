import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/callable_gateway.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/dispute_item.dart';
import '../../domain/entities/duty_item.dart';
import '../../domain/entities/household_notice.dart';
import '../../domain/repositories/household_repository.dart';

part 'household_repository_impl.g.dart';

class HouseholdRepositoryImpl implements HouseholdRepository {
  HouseholdRepositoryImpl({required this.firebaseReady, required this.gateway});

  final bool firebaseReady;
  final CallableGateway gateway;

  @override
  Future<Result<List<HouseholdNotice>>> fetchNotices({required String messId}) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.noticesCol(messId))
          .orderBy('publishedAtUtc', descending: true)
          .limit(20)
          .get();
      if (snap.docs.isEmpty) return const Result.empty();
      return Result.success(
        snap.docs.map((d) => HouseholdNotice.fromJson(<String, dynamic>{'id': d.id, 'messId': messId, ...d.data()})).toList(),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<DutyItem>>> fetchDuties({required String messId}) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final snap = await FirebaseFirestore.instance.collection(FirestorePaths.dutiesCol(messId)).limit(20).get();
      if (snap.docs.isEmpty) return const Result.empty();
      return Result.success(
        snap.docs.map((d) => DutyItem.fromJson(<String, dynamic>{'id': d.id, 'messId': messId, ...d.data()})).toList(),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<DisputeItem>>> fetchMyDisputes({required String messId}) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return const Result.empty();
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.disputesCol(messId))
          .where('uid', isEqualTo: uid)
          .limit(20)
          .get();
      if (snap.docs.isEmpty) return const Result.empty();
      return Result.success(
        snap.docs.map((d) => DisputeItem.fromJson(<String, dynamic>{'id': d.id, 'messId': messId, ...d.data()})).toList(),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createDispute({
    required String messId,
    required String subject,
    required String description,
  }) async {
    try {
      await gateway.call(
        'createDispute',
        messId: messId,
        payload: <String, dynamic>{'subject': subject, 'description': description},
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }
}

@Riverpod(keepAlive: true)
HouseholdRepository householdRepository(Ref ref) {
  return HouseholdRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    gateway: ref.watch(callableGatewayProvider),
  );
}
