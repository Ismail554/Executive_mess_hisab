// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duty_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DutyItem _$DutyItemFromJson(Map<String, dynamic> json) => _DutyItem(
  id: json['id'] as String,
  messId: json['messId'] as String,
  title: json['title'] as String,
  assigneeName: json['assigneeName'] as String,
  scheduleLabel: json['scheduleLabel'] as String? ?? '',
);

Map<String, dynamic> _$DutyItemToJson(_DutyItem instance) => <String, dynamic>{
  'id': instance.id,
  'messId': instance.messId,
  'title': instance.title,
  'assigneeName': instance.assigneeName,
  'scheduleLabel': instance.scheduleLabel,
};
