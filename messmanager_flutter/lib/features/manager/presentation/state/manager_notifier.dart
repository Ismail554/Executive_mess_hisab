import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/state/view_status.dart';
import '../../../../core/utils/result.dart';
import '../../../wallet/domain/entities/bazar_advance.dart';
import '../../../wallet/domain/entities/wallet_submission.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import '../../data/repositories/manager_repository_impl.dart';
import '../../domain/entities/cycle_financial_summary.dart';
import '../../domain/entities/financial_alert.dart';
import 'manager_state.dart';

part 'manager_notifier.g.dart';

@riverpod
class ManagerNotifier extends _$ManagerNotifier {
  @override
  ManagerState build() {
    ref.watch(authProvider.select((s) => s.membership?.uid));
    Future<void>.microtask(load);
    return const ManagerState(status: ViewStatus.loading);
  }

  String get _messId => ref.read(activeMessIdControllerProvider);
  String get _cycleId => ref.read(localStorageServiceProvider).getString(StorageKeys.activeCycleId) ?? '2026-12';

  Future<void> load() async {
    state = state.copyWith(status: ViewStatus.loading, errorKey: null);
    final repo = ref.read(managerRepositoryProvider);
    final dhaka = DhakaDateFormatter.toDhaka(DateTime.now());
    final todayIso = '${dhaka.year}-${dhaka.month.toString().padLeft(2, '0')}-${dhaka.day.toString().padLeft(2, '0')}';

    final results = await Future.wait<dynamic>([
      repo.fetchCycleSummary(messId: _messId, cycleId: _cycleId),
      repo.fetchAlerts(messId: _messId),
      repo.fetchPendingSubmissions(messId: _messId, cycleId: _cycleId),
      repo.fetchOpenAdvances(messId: _messId),
      repo.fetchCookCounts(messId: _messId, cycleId: _cycleId, dateIso: todayIso),
    ]);
    if (!ref.mounted) return;

    final sumRes = results[0] as Result<CycleFinancialSummary>;
    final alertRes = results[1] as Result<List<FinancialAlert>>;
    final subRes = results[2] as Result<List<WalletSubmission>>;
    final advRes = results[3] as Result<List<BazarAdvance>>;
    final cookRes = results[4] as Result<Map<MealSlot, int>>;

    final failure = sumRes.failureOrNull;
    if (failure != null) {
      state = state.copyWith(status: ViewStatus.error, errorKey: ErrorMapper.localizationKey(failure));
      return;
    }

    final summary = sumRes.dataOrNull;
    state = state.copyWith(
      status: summary == null ? ViewStatus.empty : ViewStatus.success,
      summary: summary,
      alerts: alertRes.dataOrNull ?? const <FinancialAlert>[],
      pendingSubmissions: subRes.dataOrNull ?? const <WalletSubmission>[],
      advances: advRes.dataOrNull ?? const <BazarAdvance>[],
      cookCounts: cookRes.dataOrNull ?? const <MealSlot, int>{},
      errorKey: null,
    );
  }

  Future<String?> reviewSubmission({
    required WalletSubmission submission,
    required String decision,
    int? approvedAmountPoisha,
    String reason = '',
  }) =>
      _runAction(() {
        final repo = ref.read(managerRepositoryProvider);
        if (submission.type == SubmissionType.bazarExpense) {
          return repo.reviewBazarInvoice(
            messId: _messId,
            cycleId: _cycleId,
            submissionId: submission.id,
            decision: decision,
            approvedAmountPoisha: approvedAmountPoisha,
            reason: reason,
          );
        }
        return repo.reviewSubmission(
          messId: _messId,
          cycleId: _cycleId,
          submissionId: submission.id,
          decision: decision,
          reason: reason,
        );
      });

  Future<String?> issueAdvance({required String memberUid, required int amountPoisha, String reference = ''}) =>
      _runAction(
        () => ref.read(managerRepositoryProvider).issueBazarAdvance(
              messId: _messId,
              cycleId: _cycleId,
              memberUid: memberUid,
              amountPoisha: amountPoisha,
              reference: reference,
            ),
      );

  Future<String?> recordReconciliation({required int countedCashPoisha, String notes = ''}) {
    final uid = ref.read(firebaseReadyProvider) ? (FirebaseAuth.instance.currentUser?.uid ?? 'u_manager') : 'u_manager';
    return _runAction(
      () => ref.read(managerRepositoryProvider).recordCashReconciliation(
            messId: _messId,
            cycleId: _cycleId,
            custodianUid: uid,
            countedCashPoisha: countedCashPoisha,
            notes: notes,
          ),
    );
  }

  Future<String?> transitionCycle(CycleStatus target, {String reason = ''}) => _runAction(
        () => ref.read(managerRepositoryProvider).transitionCycle(
              messId: _messId,
              cycleId: _cycleId,
              targetStatus: target,
              reason: reason,
            ),
      );

  Future<String?> _runAction(Future<Result<void>> Function() action) async {
    if (state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true);
    final res = await action();
    if (!ref.mounted) return null;
    state = state.copyWith(isSubmitting: false);
    return res.when(
      success: (_) {
        load();
        return null;
      },
      empty: (_) => null,
      error: (f) => ErrorMapper.localizationKey(f),
    );
  }
}
