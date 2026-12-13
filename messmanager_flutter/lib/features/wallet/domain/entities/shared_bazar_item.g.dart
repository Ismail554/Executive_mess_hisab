// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_bazar_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SharedBazarItem _$SharedBazarItemFromJson(Map<String, dynamic> json) =>
    _SharedBazarItem(
      id: json['id'] as String,
      messId: json['messId'] as String,
      summaryTitle: json['summaryTitle'] as String,
      approvedTotalPoisha: (json['approvedTotalPoisha'] as num).toInt(),
      purchaseDateIso: json['purchaseDateIso'] as String,
      buyerDisplayName: json['buyerDisplayName'] as String? ?? '',
    );

Map<String, dynamic> _$SharedBazarItemToJson(_SharedBazarItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'summaryTitle': instance.summaryTitle,
      'approvedTotalPoisha': instance.approvedTotalPoisha,
      'purchaseDateIso': instance.purchaseDateIso,
      'buyerDisplayName': instance.buyerDisplayName,
    };
