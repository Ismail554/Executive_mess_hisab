import '../../../../core/utils/result.dart';
import '../entities/dispute_item.dart';
import '../entities/duty_item.dart';
import '../entities/household_notice.dart';

abstract interface class HouseholdRepository {
  Future<Result<List<HouseholdNotice>>> fetchNotices({required String messId});
  Future<Result<List<DutyItem>>> fetchDuties({required String messId});
  Future<Result<List<DisputeItem>>> fetchMyDisputes({required String messId});
  Future<Result<void>> createDispute({
    required String messId,
    required String subject,
    required String description,
  });
}
