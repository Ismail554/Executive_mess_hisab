import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/callable_functions.dart';
import '../../../../core/firebase/callable_gateway.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/member_bill.dart';
import '../../domain/repositories/bills_repository.dart';

part 'bills_repository_impl.g.dart';

class BillsRepositoryImpl implements BillsRepository {
  BillsRepositoryImpl({required this.firebaseReady, required this.gateway});

  final bool firebaseReady;
  final CallableGateway gateway;

  @override
  Future<Result<List<MemberBill>>> fetchMyBills({required String messId, required String cycleId}) async {
    if (!firebaseReady || cycleId.isEmpty) return const Result.empty();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return const Result.empty();

      final snapshot = await FirebaseFirestore.instance
          .collection(FirestorePaths.billAllocationsCol(messId, cycleId))
          .where('uid', isEqualTo: user.uid)
          .get();

      if (snapshot.docs.isEmpty) return const Result.empty();
      final items = snapshot.docs
          .map((doc) => MemberBill.fromJson(<String, dynamic>{'id': doc.id, 'messId': messId, 'cycleId': cycleId, ...doc.data()}))
          .toList();
      return Result.success(items);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> submitHousingPayment({
    required String messId,
    required String cycleId,
    required String billId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  }) async {
    try {
      await gateway.call(
        CallableFunctions.submitHousingPayment,
        messId: messId,
        payload: <String, dynamic>{
          'cycleId': cycleId,
          'billId': billId,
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
}

@Riverpod(keepAlive: true)
BillsRepository billsRepository(Ref ref) {
  return BillsRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    gateway: ref.watch(callableGatewayProvider),
  );
}
