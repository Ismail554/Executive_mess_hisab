// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_home_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MemberHomeSnapshot _$MemberHomeSnapshotFromJson(Map<String, dynamic> json) =>
    _MemberHomeSnapshot(
      messId: json['messId'] as String,
      cycleId: json['cycleId'] as String,
      cycleStatus:
          $enumDecodeNullable(_$CycleStatusEnumMap, json['cycleStatus']) ??
          CycleStatus.open,
      postedMealBalancePoisha:
          (json['postedMealBalancePoisha'] as num?)?.toInt() ?? 0,
      estimatedMealLiabilityPoisha:
          (json['estimatedMealLiabilityPoisha'] as num?)?.toInt() ?? 0,
      estimatedAvailableMealPoisha:
          (json['estimatedAvailableMealPoisha'] as num?)?.toInt() ?? 0,
      suggestedTopUpPoisha:
          (json['suggestedTopUpPoisha'] as num?)?.toInt() ?? 0,
      housingDuePoisha: (json['housingDuePoisha'] as num?)?.toInt() ?? 0,
      provisionalMealRatePoisha:
          (json['provisionalMealRatePoisha'] as num?)?.toInt() ?? 0,
      nextMealCutoffUtc: json['nextMealCutoffUtc'] == null
          ? null
          : DateTime.parse(json['nextMealCutoffUtc'] as String),
    );

Map<String, dynamic> _$MemberHomeSnapshotToJson(_MemberHomeSnapshot instance) =>
    <String, dynamic>{
      'messId': instance.messId,
      'cycleId': instance.cycleId,
      'cycleStatus': _$CycleStatusEnumMap[instance.cycleStatus]!,
      'postedMealBalancePoisha': instance.postedMealBalancePoisha,
      'estimatedMealLiabilityPoisha': instance.estimatedMealLiabilityPoisha,
      'estimatedAvailableMealPoisha': instance.estimatedAvailableMealPoisha,
      'suggestedTopUpPoisha': instance.suggestedTopUpPoisha,
      'housingDuePoisha': instance.housingDuePoisha,
      'provisionalMealRatePoisha': instance.provisionalMealRatePoisha,
      'nextMealCutoffUtc': instance.nextMealCutoffUtc?.toIso8601String(),
    };

const _$CycleStatusEnumMap = {
  CycleStatus.draft: 'draft',
  CycleStatus.open: 'open',
  CycleStatus.closing: 'closing',
  CycleStatus.closed: 'closed',
};
