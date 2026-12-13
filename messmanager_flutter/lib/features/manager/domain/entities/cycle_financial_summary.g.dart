// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle_financial_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CycleFinancialSummary _$CycleFinancialSummaryFromJson(
  Map<String, dynamic> json,
) => _CycleFinancialSummary(
  messId: json['messId'] as String,
  cycleId: json['cycleId'] as String,
  cycleStatus:
      $enumDecodeNullable(_$CycleStatusEnumMap, json['cycleStatus']) ??
      CycleStatus.open,
  approvedBazarExpensePoisha:
      (json['approvedBazarExpensePoisha'] as num?)?.toInt() ?? 0,
  netCashCollectionPoisha:
      (json['netCashCollectionPoisha'] as num?)?.toInt() ?? 0,
  personalBazarCreditsPoisha:
      (json['personalBazarCreditsPoisha'] as num?)?.toInt() ?? 0,
  collectionGapPoisha: (json['collectionGapPoisha'] as num?)?.toInt() ?? 0,
  reconciliationDiscrepancyPoisha:
      (json['reconciliationDiscrepancyPoisha'] as num?)?.toInt() ?? 0,
  outstandingAdvancesPoisha:
      (json['outstandingAdvancesPoisha'] as num?)?.toInt() ?? 0,
  pendingSubmissionsCount:
      (json['pendingSubmissionsCount'] as num?)?.toInt() ?? 0,
  monthlyTargetPoisha: (json['monthlyTargetPoisha'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CycleFinancialSummaryToJson(
  _CycleFinancialSummary instance,
) => <String, dynamic>{
  'messId': instance.messId,
  'cycleId': instance.cycleId,
  'cycleStatus': _$CycleStatusEnumMap[instance.cycleStatus]!,
  'approvedBazarExpensePoisha': instance.approvedBazarExpensePoisha,
  'netCashCollectionPoisha': instance.netCashCollectionPoisha,
  'personalBazarCreditsPoisha': instance.personalBazarCreditsPoisha,
  'collectionGapPoisha': instance.collectionGapPoisha,
  'reconciliationDiscrepancyPoisha': instance.reconciliationDiscrepancyPoisha,
  'outstandingAdvancesPoisha': instance.outstandingAdvancesPoisha,
  'pendingSubmissionsCount': instance.pendingSubmissionsCount,
  'monthlyTargetPoisha': instance.monthlyTargetPoisha,
};

const _$CycleStatusEnumMap = {
  CycleStatus.draft: 'draft',
  CycleStatus.open: 'open',
  CycleStatus.closing: 'closing',
  CycleStatus.closed: 'closed',
};
