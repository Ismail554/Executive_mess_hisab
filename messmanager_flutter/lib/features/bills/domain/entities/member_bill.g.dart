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
      'paidAmountPoisha': instance.paidAmountPoisha,
      'dueDateIso': instance.dueDateIso,
      'isSettled': instance.isSettled,
    };
