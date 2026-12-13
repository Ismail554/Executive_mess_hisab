// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_notice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HouseholdNotice _$HouseholdNoticeFromJson(Map<String, dynamic> json) =>
    _HouseholdNotice(
      id: json['id'] as String,
      messId: json['messId'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      version: (json['version'] as num?)?.toInt() ?? 1,
      publishedAtUtc: json['publishedAtUtc'] == null
          ? null
          : DateTime.parse(json['publishedAtUtc'] as String),
    );

Map<String, dynamic> _$HouseholdNoticeToJson(_HouseholdNotice instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'title': instance.title,
      'body': instance.body,
      'version': instance.version,
      'publishedAtUtc': instance.publishedAtUtc?.toIso8601String(),
    };
