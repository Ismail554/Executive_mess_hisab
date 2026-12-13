import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:messmanager/core/domain/mess_enums.dart';
import 'package:messmanager/core/providers/core_providers.dart';
import 'package:messmanager/core/state/view_status.dart';
import 'package:messmanager/core/utils/result.dart';
import 'package:messmanager/features/manager/data/repositories/manager_repository_impl.dart';
import 'package:messmanager/features/manager/domain/entities/cycle_financial_summary.dart';
import 'package:messmanager/features/manager/domain/entities/financial_alert.dart';
import 'package:messmanager/features/manager/domain/repositories/manager_repository.dart';
import 'package:messmanager/features/manager/presentation/state/manager_notifier.dart';
import 'package:messmanager/features/wallet/domain/entities/bazar_advance.dart';
import 'package:messmanager/features/wallet/domain/entities/wallet_submission.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubManagerRepo implements ManagerRepository {
  @override
  Future<Result<List<FinancialAlert>>> fetchAlerts({required String messId}) async => const Result.success([
        FinancialAlert(
          id: 'gap_1',
          messId: 'executive_mess_1',
          kind: FinancialAlertKind.collectionGap,
          deltaPoisha: -75000,
        ),
      ]);

  @override
  Future<Result<Map<MealSlot, int>>> fetchCookCounts({
    required String messId,
    required String cycleId,
    required String dateIso,
  }) async =>
      const Result.success({MealSlot.breakfast: 3, MealSlot.lunch: 5, MealSlot.dinner: 4});

  @override
  Future<Result<CycleFinancialSummary>> fetchCycleSummary({required String messId, required String cycleId}) async =>
      const Result.success(
        CycleFinancialSummary(
          messId: 'executive_mess_1',
          cycleId: '2026-12',
          approvedBazarExpensePoisha: 425000,
          netCashCollectionPoisha: 350000,
          personalBazarCreditsPoisha: 120000,
          collectionGapPoisha: -75000,
          reconciliationDiscrepancyPoisha: 0,
        ),
      );

  @override
  Future<Result<List<BazarAdvance>>> fetchOpenAdvances({required String messId}) async => const Result.empty();

  @override
  Future<Result<List<WalletSubmission>>> fetchPendingSubmissions({required String messId, required String cycleId}) async =>
      const Result.empty();

  @override
  Future<Result<void>> issueBazarAdvance({
    required String messId,
    required String cycleId,
    required String memberUid,
    required int amountPoisha,
    String reference = '',
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> recordCashReconciliation({
    required String messId,
    required String cycleId,
    required String custodianUid,
    required int countedCashPoisha,
    String notes = '',
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> reviewBazarInvoice({
    required String messId,
    required String cycleId,
    required String submissionId,
    required String decision,
    int? approvedAmountPoisha,
    int? advanceAllocatedPoisha,
    int? personalCreditPoisha,
    String reason = '',
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> reviewSubmission({
    required String messId,
    required String cycleId,
    required String submissionId,
    required String decision,
    String reason = '',
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> transitionCycle({
    required String messId,
    required String cycleId,
    required CycleStatus targetStatus,
    String reason = '',
  }) async =>
      const Result.success(null);
}

void main() {
  test('ManagerNotifier separates operational collection gap D-C from cash discrepancy', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        managerRepositoryProvider.overrideWithValue(_StubManagerRepo()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(managerProvider.notifier).load();
    final state = container.read(managerProvider);

    expect(state.status, ViewStatus.success);
    expect(state.summary?.collectionGapPoisha, -75000);
    expect(state.summary?.reconciliationDiscrepancyPoisha, 0);
    expect(state.alerts.first.kind, FinancialAlertKind.collectionGap);
    expect(state.cookCounts[MealSlot.lunch], 5);
  });
}
