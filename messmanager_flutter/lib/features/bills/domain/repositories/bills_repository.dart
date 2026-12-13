import '../../../../core/utils/result.dart';
import '../entities/member_bill.dart';

/// Contract for loading resident housing/utility allocations and submitting housing payments.
abstract interface class BillsRepository {
  Future<Result<List<MemberBill>>> fetchMyBills({required String messId, required String cycleId});

  Future<Result<void>> submitHousingPayment({
    required String messId,
    required String cycleId,
    required String billId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  });
}
