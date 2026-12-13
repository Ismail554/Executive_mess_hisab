import '../../../../core/domain/mess_enums.dart';
import '../../../../core/utils/result.dart';
import '../../../wallet/domain/entities/bazar_advance.dart';
import '../../../wallet/domain/entities/wallet_submission.dart';
import '../entities/cycle_financial_summary.dart';
import '../entities/financial_alert.dart';

/// Contract for loading manager cycle projections and executing operational commands.
abstract interface class ManagerRepository {
  Future<Result<CycleFinancialSummary>> fetchCycleSummary({required String messId, required String cycleId});
  Future<Result<List<FinancialAlert>>> fetchAlerts({required String messId});
  Future<Result<List<WalletSubmission>>> fetchPendingSubmissions({required String messId, required String cycleId});
  Future<Result<List<BazarAdvance>>> fetchOpenAdvances({required String messId});
  Future<Result<Map<MealSlot, int>>> fetchCookCounts({
    required String messId,
    required String cycleId,
    required String dateIso,
  });

  Future<Result<void>> reviewBazarInvoice({
    required String messId,
    required String cycleId,
    required String submissionId,
    required String decision,
    int? approvedAmountPoisha,
    int? advanceAllocatedPoisha,
    int? personalCreditPoisha,
    String reason = '',
  });

  Future<Result<void>> reviewSubmission({
    required String messId,
    required String cycleId,
    required String submissionId,
    required String decision,
    String reason = '',
  });

  Future<Result<void>> issueBazarAdvance({
    required String messId,
    required String cycleId,
    required String memberUid,
    required int amountPoisha,
    String reference = '',
  });

  Future<Result<void>> recordCashReconciliation({
    required String messId,
    required String cycleId,
    required String custodianUid,
    required int countedCashPoisha,
    String notes = '',
  });

  Future<Result<void>> transitionCycle({
    required String messId,
    required String cycleId,
    required CycleStatus targetStatus,
    String reason = '',
  });
}
