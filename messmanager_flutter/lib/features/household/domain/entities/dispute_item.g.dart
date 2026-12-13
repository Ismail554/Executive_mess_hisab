// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dispute_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DisputeItem _$DisputeItemFromJson(Map<String, dynamic> json) => _DisputeItem(
  id: json['id'] as String,
  messId: json['messId'] as String,
  uid: json['uid'] as String,
  subject: json['subject'] as String,
  description: json['description'] as String,
  status: json['status'] as String? ?? 'open',
  createdAtUtc: json['createdAtUtc'] == null
      ? null
      : DateTime.parse(json['createdAtUtc'] as String),
);

Map<String, dynamic> _$DisputeItemToJson(_DisputeItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'uid': instance.uid,
      'subject': instance.subject,
      'description': instance.description,
      'status': instance.status,
      'createdAtUtc': instance.createdAtUtc?.toIso8601String(),
    };
