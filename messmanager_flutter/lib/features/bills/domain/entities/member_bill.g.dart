// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_bill.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MemberBill _$MemberBillFromJson(Map<String, dynamic> json) => _MemberBill(
  id: json['id'] as String,
  messId: json['messId'] as String,
  cycleId: json['cycleId'] as String,
  title: json['title'] as String,
  servicePeriodLabel: json['servicePeriodLabel'] as String,
  shareAmountPoisha: (json['shareAmountPoisha'] as num).toInt(),
  memberCode: json['memberCode'] as String? ?? '',
  memberName: json['memberName'] as String? ?? '',
  seatRentPoisha: (json['seatRentPoisha'] as num?)?.toInt() ?? 0,
  gasPoisha: (json['gasPoisha'] as num?)?.toInt() ?? 0,
  internetPoisha: (json['internetPoisha'] as num?)?.toInt() ?? 0,
  electricityPoisha: (json['electricityPoisha'] as num?)?.toInt() ?? 0,
  utilityTotalPoisha: (json['utilityTotalPoisha'] as num?)?.toInt() ?? 0,
  khalaBillPoisha: (json['khalaBillPoisha'] as num?)?.toInt() ?? 0,
  previousDuePoisha: (json['previousDuePoisha'] as num?)?.toInt() ?? 0,
  paidAmountPoisha: (json['paidAmountPoisha'] as num?)?.toInt() ?? 0,
  dueDateIso: json['dueDateIso'] as String? ?? '',
  isSettled: json['isSettled'] as bool? ?? false,
);

Map<String, dynamic> _$MemberBillToJson(_MemberBill instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'cycleId': instance.cycleId,
      'title': instance.title,
      'servicePeriodLabel': instance.servicePeriodLabel,
      'shareAmountPoisha': instance.shareAmountPoisha,
      'memberCode': instance.memberCode,
      'memberName': instance.memberName,
      'seatRentPoisha': instance.seatRentPoisha,
      'gasPoisha': instance.gasPoisha,
      'internetPoisha': instance.internetPoisha,
      'electricityPoisha': instance.electricityPoisha,
      'utilityTotalPoisha': instance.utilityTotalPoisha,
      'khalaBillPoisha': instance.khalaBillPoisha,
      'previousDuePoisha': instance.previousDuePoisha,
      'paidAmountPoisha': instance.paidAmountPoisha,
      'dueDateIso': instance.dueDateIso,
      'isSettled': instance.isSettled,
    };
