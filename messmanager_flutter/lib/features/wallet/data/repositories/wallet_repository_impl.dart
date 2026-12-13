import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/callable_functions.dart';
import '../../../../core/firebase/callable_gateway.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/bazar_advance.dart';
import '../../domain/entities/shared_bazar_item.dart';
import '../../domain/entities/wallet_submission.dart';
import '../../domain/repositories/wallet_repository.dart';

part 'wallet_repository_impl.g.dart';

class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl({required this.firebaseReady, required this.gateway});

  final bool firebaseReady;
  final CallableGateway gateway;

  @override
  Future<Result<List<WalletSubmission>>> fetchMySubmissions({required String messId, required String cycleId}) async {
    if (!firebaseReady || cycleId.isEmpty) return const Result.empty();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return const Result.empty();
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.submissionsCol(messId, cycleId))
          .orderBy('submittedAtUtc', descending: true)
          .limit(60)
          .get();
      if (snap.docs.isEmpty) return const Result.empty();
      return Result.success(
        snap.docs
            .map((d) => WalletSubmission.fromJson(<String, dynamic>{'id': d.id, 'messId': messId, 'cycleId': cycleId, ...d.data()}))
            .toList(),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<BazarAdvance>>> fetchMyAdvances({required String messId}) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return const Result.empty();
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.bazarAdvancesCol(messId))
          .where('memberUid', isEqualTo: uid)
          .orderBy('createdAtUtc', descending: true)
          .limit(20)
          .get();
      if (snap.docs.isEmpty) return const Result.empty();
      return Result.success(
        snap.docs.map((d) => BazarAdvance.fromJson(<String, dynamic>{'id': d.id, 'messId': messId, ...d.data()})).toList(),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<SharedBazarItem>>> fetchSharedBazar({required String messId}) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.sharedBazarViewsCol(messId))
          .orderBy('purchaseDateIso', descending: true)
          .limit(30)
          .get();
      if (snap.docs.isEmpty) return const Result.empty();
      return Result.success(
        snap.docs.map((d) => SharedBazarItem.fromJson(<String, dynamic>{'id': d.id, 'messId': messId, ...d.data()})).toList(),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> submitDepositTopup({
    required String messId,
    required String cycleId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  }) async {
    try {
      await gateway.call(
        CallableFunctions.submitDepositTopup,
        messId: messId,
        payload: <String, dynamic>{
          'cycleId': cycleId,
          'amountPoisha': amountPoisha,
          'paymentMethod': paymentMethod,
          'transferReference': transferReference,
        },
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> submitBazarInvoice({
    required String messId,
    required String cycleId,
    required String title,
    required int originalAmountPoisha,
    required FundingSourceType fundingSource,
    String? advanceId,
    int advanceAllocatedPoisha = 0,
    int personalCreditPoisha = 0,
    required String purchaseDateIso,
    List<String> coBuyers = const <String>[],
  }) async {
    try {
      await gateway.call(
        CallableFunctions.submitBazarInvoice,
        messId: messId,
        payload: <String, dynamic>{
          'cycleId': cycleId,
          'title': title,
          'originalAmountPoisha': originalAmountPoisha,
          'fundingSource': fundingSource.name,
          'advanceId': advanceId,
          'advanceAllocatedPoisha': advanceAllocatedPoisha,
          'personalCreditPoisha': personalCreditPoisha,
          'purchaseDateIso': purchaseDateIso,
          'coBuyers': coBuyers,
        },
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> requestRefundOrCarryForward({
    required String messId,
    required String cycleId,
    required RefundChoice choice,
    int requestedAmountPoisha = 0,
  }) async {
    try {
      await gateway.call(
        CallableFunctions.requestRefundOrCarryForward,
        messId: messId,
        payload: <String, dynamic>{
          'cycleId': cycleId,
          'choice': choice.name,
          'requestedAmountPoisha': requestedAmountPoisha,
        },
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }
}

@Riverpod(keepAlive: true)
WalletRepository walletRepository(Ref ref) {
  return WalletRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    gateway: ref.watch(callableGatewayProvider),
  );
}
