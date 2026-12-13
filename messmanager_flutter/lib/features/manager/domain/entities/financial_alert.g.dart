// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'financial_alert.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FinancialAlert _$FinancialAlertFromJson(Map<String, dynamic> json) =>
    _FinancialAlert(
      id: json['id'] as String,
      messId: json['messId'] as String,
      kind: $enumDecode(_$FinancialAlertKindEnumMap, json['kind']),
      deltaPoisha: (json['deltaPoisha'] as num).toInt(),
      isAcknowledged: json['isAcknowledged'] as bool? ?? false,
      createdAtUtc: json['createdAtUtc'] == null
          ? null
          : DateTime.parse(json['createdAtUtc'] as String),
    );

Map<String, dynamic> _$FinancialAlertToJson(_FinancialAlert instance) =>
    <String, dynamic>{
      'id': instance.id,
      'messId': instance.messId,
      'kind': _$FinancialAlertKindEnumMap[instance.kind]!,
      'deltaPoisha': instance.deltaPoisha,
      'isAcknowledged': instance.isAcknowledged,
      'createdAtUtc': instance.createdAtUtc?.toIso8601String(),
    };

const _$FinancialAlertKindEnumMap = {
  FinancialAlertKind.collectionGap: 'collectionGap',
  FinancialAlertKind.reconciliationDiscrepancy: 'reconciliationDiscrepancy',
  FinancialAlertKind.integrityAlert: 'integrityAlert',
};
