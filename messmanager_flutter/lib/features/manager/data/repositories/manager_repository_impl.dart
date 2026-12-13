import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/firebase/callable_functions.dart';
import '../../../../core/firebase/callable_gateway.dart';
import '../../../../core/firebase/firestore_paths.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/result.dart';
import '../../../wallet/domain/entities/bazar_advance.dart';
import '../../../wallet/domain/entities/wallet_submission.dart';
import '../../domain/entities/cycle_financial_summary.dart';
import '../../domain/entities/financial_alert.dart';
import '../../domain/repositories/manager_repository.dart';

part 'manager_repository_impl.g.dart';

class ManagerRepositoryImpl implements ManagerRepository {
  ManagerRepositoryImpl({required this.firebaseReady, required this.gateway});

  final bool firebaseReady;
  final CallableGateway gateway;

  @override
  Future<Result<CycleFinancialSummary>> fetchCycleSummary({required String messId, required String cycleId}) async {
    if (!firebaseReady || cycleId.isEmpty) return const Result.empty();
    try {
      final doc = await FirebaseFirestore.instance.doc(FirestorePaths.financialSummaryDoc(messId, cycleId)).get();
      final data = doc.data();
      if (!doc.exists || data == null) return const Result.empty();
      return Result.success(
        CycleFinancialSummary.fromJson(<String, dynamic>{'messId': messId, 'cycleId': cycleId, ...data}),
      );
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<FinancialAlert>>> fetchAlerts({required String messId}) => _fetchList(
        () => FirebaseFirestore.instance.collection(FirestorePaths.financialAlertsCol(messId)).limit(20).get(),
        (id, data) => FinancialAlert.fromJson(<String, dynamic>{'id': id, 'messId': messId, ...data}),
      );

  @override
  Future<Result<List<WalletSubmission>>> fetchPendingSubmissions({required String messId, required String cycleId}) =>
      cycleId.isEmpty
          ? Future<Result<List<WalletSubmission>>>.value(const Result.empty())
          : _fetchList(
              () => FirebaseFirestore.instance
                  .collection(FirestorePaths.submissionsCol(messId, cycleId))
                  .where('status', isEqualTo: 'pending')
                  .orderBy('submittedAtUtc', descending: true)
                  .limit(30)
                  .get(),
              (id, data) =>
                  WalletSubmission.fromJson(<String, dynamic>{'id': id, 'messId': messId, 'cycleId': cycleId, ...data}),
            );

  @override
  Future<Result<List<BazarAdvance>>> fetchOpenAdvances({required String messId}) => _fetchList(
        () => FirebaseFirestore.instance.collection(FirestorePaths.bazarAdvancesCol(messId)).limit(25).get(),
        (id, data) => BazarAdvance.fromJson(<String, dynamic>{'id': id, 'messId': messId, ...data}),
      );

  @override
  Future<Result<Map<MealSlot, int>>> fetchCookCounts({
    required String messId,
    required String cycleId,
    required String dateIso,
  }) async {
    if (!firebaseReady || cycleId.isEmpty) return const Result.empty();
    try {
      final snap = await FirebaseFirestore.instance
          .collection(FirestorePaths.mealOrdersCol(messId, cycleId))
          .where('dateIso', isEqualTo: dateIso)
          .get();
      final totals = <MealSlot, int>{MealSlot.breakfast: 0, MealSlot.lunch: 0, MealSlot.dinner: 0};
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['status'] == 'cancelled') continue;
        final slot = MealSlot.values.where((s) => s.name == data['slot']).firstOrNull;
        if (slot == null) continue;
        final guests = (data['guestCount'] as num?)?.toInt() ?? 0;
        final weight = (data['weightUnits'] as num?)?.toInt() ?? 0;
        if (weight > 0) totals[slot] = (totals[slot] ?? 0) + 1 + guests;
      }
      return Result.success(totals);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> reviewBazarInvoice({
    required String messId, required String cycleId, required String submissionId, required String decision,
    int? approvedAmountPoisha, int? advanceAllocatedPoisha, int? personalCreditPoisha, String reason = '',
  }) => _call(CallableFunctions.reviewBazarInvoice, messId, <String, dynamic>{
        'cycleId': cycleId, 'submissionId': submissionId, 'decision': decision,
        'approvedAmountPoisha': ?approvedAmountPoisha, 'advanceAllocatedPoisha': ?advanceAllocatedPoisha,
        'personalCreditPoisha': ?personalCreditPoisha, 'reason': reason,
      });

  @override
  Future<Result<void>> reviewSubmission({
    required String messId, required String cycleId, required String submissionId, required String decision,
    String reason = '',
  }) => _call('reviewSubmission', messId, <String, dynamic>{
        'cycleId': cycleId, 'submissionId': submissionId, 'decision': decision, 'reason': reason,
      });

  @override
  Future<Result<void>> issueBazarAdvance({
    required String messId, required String cycleId, required String memberUid, required int amountPoisha,
    String reference = '',
  }) => _call(CallableFunctions.issueBazarAdvance, messId, <String, dynamic>{
        'cycleId': cycleId, 'memberUid': memberUid, 'amountPoisha': amountPoisha, 'reference': reference,
      });

  @override
  Future<Result<void>> recordCashReconciliation({
    required String messId, required String cycleId, required String custodianUid, required int countedCashPoisha,
    String notes = '',
  }) => _call(CallableFunctions.recordCashReconciliation, messId, <String, dynamic>{
        'cycleId': cycleId, 'custodianUid': custodianUid, 'countedCashPoisha': countedCashPoisha, 'notes': notes,
      });

  @override
  Future<Result<void>> transitionCycle({
    required String messId, required String cycleId, required CycleStatus targetStatus, String reason = '',
  }) => _call(CallableFunctions.transitionBillingCycle, messId, <String, dynamic>{
        'cycleId': cycleId, 'targetStatus': targetStatus.name, 'reason': reason,
      });

  Future<Result<List<T>>> _fetchList<T>(
    Future<QuerySnapshot<Map<String, dynamic>>> Function() query,
    T Function(String id, Map<String, dynamic> data) mapper,
  ) async {
    if (!firebaseReady) return const Result.empty();
    try {
      final snap = await query();
      if (snap.docs.isEmpty) return const Result.empty();
      return Result.success(snap.docs.map((d) => mapper(d.id, d.data())).toList());
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }

  Future<Result<void>> _call(String fn, String messId, Map<String, dynamic> payload) async {
    try {
      await gateway.call(fn, messId: messId, payload: payload);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.error(ErrorMapper.toFailure(e));
    }
  }
}

@Riverpod(keepAlive: true)
ManagerRepository managerRepository(Ref ref) {
  return ManagerRepositoryImpl(
    firebaseReady: ref.watch(firebaseReadyProvider),
    gateway: ref.watch(callableGatewayProvider),
  );
}
