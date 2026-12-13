import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/callable_functions.dart';
import '../../../../core/firebase/callable_gateway.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/settlement_models.dart';
import '../../domain/repositories/settlement_repository.dart';

part 'settlement_repository_impl.g.dart';

class SettlementRepositoryImpl implements SettlementRepository {
  SettlementRepositoryImpl({required this.firebaseReady, required this.gateway});

  final bool firebaseReady;
  final CallableGateway gateway;

  @override
  Future<Result<CycleSettlementMatrix>> fetchSettlementMatrix({
    required String messId,
    required String cycleId,
    bool recompute = false,
  }) async {
    if (!firebaseReady || cycleId.isEmpty) return const Result.empty();
    try {
      if (!recompute) {
        final doc = await FirebaseFirestore.instance.doc(FirestorePaths.settlementMatrixDoc(messId, cycleId)).get();
        final data = doc.data();
        if (doc.exists && data != null) {
          return Result.success(CycleSettlementMatrix.fromJson(data));
        }
      }
      final raw = await gateway.call(
        CallableFunctions.getCycleSettlementMatrix,
        messId: messId,
        payload: <String, dynamic>{'cycleId': cycleId},
      );
      if (raw.isNotEmpty) {
        return Result.success(CycleSettlementMatrix.fromJson(raw));
      }
      return const Result.empty();
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createSpecialEvent({
    required String messId,
    required String cycleId,
    required String title,
    required String eventDateIso,
    String notes = '',
  }) async {
    try {
      await gateway.call(
        CallableFunctions.createSpecialEvent,
        messId: messId,
        payload: <String, dynamic>{
          'cycleId': cycleId,
          'title': title,
          'eventDateIso': eventDateIso,
          'notes': notes,
        },
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> recordSpecialEventEntry({
    required String messId,
    required String eventId,
    required String entryType,
    String memberName = '',
    String itemName = '',
    required int amountPoisha,
  }) async {
    try {
      await gateway.call(
        CallableFunctions.recordSpecialEventEntry,
        messId: messId,
        payload: <String, dynamic>{
          'eventId': eventId,
          'entryType': entryType,
          'memberName': memberName,
          'itemName': itemName,
          'amountPoisha': amountPoisha,
        },
      );
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }
}

@Riverpod(keepAlive: true)
SettlementRepository settlementRepository(Ref ref) {
  return SettlementRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    gateway: ref.watch(callableGatewayProvider),
  );
}
