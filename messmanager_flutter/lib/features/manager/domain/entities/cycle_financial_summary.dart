import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/mess_enums.dart';

part 'cycle_financial_summary.freezed.dart';
part 'cycle_financial_summary.g.dart';

/// Server-computed cycle financial metrics (`financialSummary/current`) in integer `poisha`.
@freezed
abstract class CycleFinancialSummary with _$CycleFinancialSummary {
  const CycleFinancialSummary._();

  const factory CycleFinancialSummary({
    required String messId,
    required String cycleId,
    @Default(CycleStatus.open) CycleStatus cycleStatus,
    @Default(0) int approvedBazarExpensePoisha,
    @Default(0) int netCashCollectionPoisha,
    @Default(0) int personalBazarCreditsPoisha,
    @Default(0) int collectionGapPoisha,
    @Default(0) int reconciliationDiscrepancyPoisha,
    @Default(0) int outstandingAdvancesPoisha,
    @Default(0) int pendingSubmissionsCount,
    @Default(0) int monthlyTargetPoisha,
  }) = _CycleFinancialSummary;

  factory CycleFinancialSummary.fromJson(Map<String, dynamic> json) => _$CycleFinancialSummaryFromJson(json);
}
