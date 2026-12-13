import '../../../../core/domain/mess_enums.dart';
import '../../../../core/utils/result.dart';
import '../entities/bazar_advance.dart';
import '../entities/shared_bazar_item.dart';
import '../entities/wallet_submission.dart';

/// Contract for reading wallet projections and submitting V4 financial commands.
abstract interface class WalletRepository {
  Future<Result<List<WalletSubmission>>> fetchMySubmissions({required String messId, required String cycleId});
  Future<Result<List<BazarAdvance>>> fetchMyAdvances({required String messId});
  Future<Result<List<SharedBazarItem>>> fetchSharedBazar({required String messId});

  Future<Result<void>> submitDepositTopup({
    required String messId,
    required String cycleId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  });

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
  });

  Future<Result<void>> requestRefundOrCarryForward({
    required String messId,
    required String cycleId,
    required RefundChoice choice,
    int requestedAmountPoisha = 0,
  });
}
