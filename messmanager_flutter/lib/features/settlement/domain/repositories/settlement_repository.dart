import '../../../../core/utils/result.dart';
import '../entities/settlement_models.dart';

/// Contract for loading mess-wide monthly settlement matrix and recording event/exit entries.
abstract interface class SettlementRepository {
  Future<Result<CycleSettlementMatrix>> fetchSettlementMatrix({
    required String messId,
    required String cycleId,
    bool recompute = false,
  });

  Future<Result<void>> createSpecialEvent({
    required String messId,
    required String cycleId,
    required String title,
    required String eventDateIso,
    String notes = '',
  });

  Future<Result<void>> recordSpecialEventEntry({
    required String messId,
    required String eventId,
    required String entryType,
    String memberName = '',
    String itemName = '',
    required int amountPoisha,
  });
}
